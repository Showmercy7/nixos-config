// 顶部栏两件事：
// 1) 叠加 panel-tweak.css，让右侧所有指示器用同一套水平节奏；
// 2) 把第三方托盘指示器（appindicator 注册的角色，含 legacy tray）连同它们的
//    St.Bin 容器，从右侧面板搬进 QuickSettings 的图标盒子（Wi‑Fi、音量、电池那一排），
//    这样它们不再是独立的几块，间距由同一排的 spacing 统一。
//    菜单按按钮自身坐标弹出，所以点击行为不变。
import GLib from 'gi://GLib';
import St from 'gi://St';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

const MOVED_CLASS = 'wbtray';
const WIN_ICON = 'distributor-logo-windows';
// addToStatusArea 注册的角色名：appindicator-* 是第三方托盘；kimpanel 是输入法指示器
const EXACT_ROLES = ['kimpanel'];

export function isTrayRole(role) {
    return role.startsWith('appindicator-') || EXACT_ROLES.includes(role);
}

function iconNameOf(actor) {
    let name = '';
    try { name = actor.icon_name ?? ''; } catch (_) {}
    if (!name) {
        try { name = actor.gicon?.get_names?.()?.[0] ?? ''; } catch (_) {}
    }
    return name;
}

function descendants(actor) {
    const out = [];
    const walk = (a) => {
        if (!a) return;
        try {
            if (a.is_finalized?.()) return;
        } catch (_) {
            return;
        }
        out.push(a);
        let children = [];
        try {
            children = a.get_children?.() ?? [];
        } catch (_) {
            return;
        }
        for (const child of children) walk(child);
    };
    walk(actor);
    return out;
}

// 只换外观，不动 actor 父级和信号，点击仍然打开 QuickSettings 菜单
function replaceKeyboardIcon(container) {
    for (const actor of descendants(container)) {
        try {
            if (!(actor instanceof St.Icon)) continue;
            const name = iconNameOf(actor);
            if (!/keyboard|kbd|input|fcitx|ibus|layout/i.test(name)) continue;
            try { actor.gicon = null; } catch (_) {}
            actor.icon_name = WIN_ICON;
            log(`wb-panel-tweak: 键盘图标已替换为 ${WIN_ICON} (原 ${name})`);
            return true;
        } catch (_) {
            continue;
        }
    }
    return false;
}

// 找出当前挂在右侧面板上、需要搬走的容器（St.Bin），返回 [{role, container}]
export function findTrayContainers() {
    const found = [];
    for (const [role, indicator] of Object.entries(Main.panel.statusArea)) {
        if (!indicator || !isTrayRole(role))
            continue;
        const container = indicator.container ?? indicator;
        if (container?.get_parent?.() !== Main.panel._rightBox)
            continue;
        found.push({role, container});
    }
    return found;
}

// 搬进状态图标盒子；返回搬走的容器数组（供 disable 还原）
export function moveTrayContainers(statusBox) {
    const moved = [];
    let at = 0;
    for (const {role, container} of findTrayContainers()) {
        const index = Main.panel._rightBox.get_children().indexOf(container);
        Main.panel._rightBox.remove_child(container);
        container.add_style_class_name(MOVED_CLASS);
        // 插到盒子最左边，保持"托盘图标在系统图标左侧"的顺序
        statusBox.insert_child_at_index(container, at++);
        moved.push({role, container, index});
    }
    return moved;
}

export default class extends Extension {
    enable() {
        this._theme = St.ThemeContext.get_for_stage(global.stage).get_theme();
        this._css = this.dir.get_child('panel-tweak.css');
        this._theme.load_stylesheet(this._css);

        this._moved = [];
        this._idleId = 0;
        this._rightBox = Main.panel._rightBox;
        this._statusBox = Main.panel.statusArea.quickSettings?._indicators ?? null;

        if (!this._statusBox) {
            log('wb-panel-tweak: quickSettings._indicators 缺失，只应用样式表');
            return;
        }

        this._sync();
        this._childAddedId = this._rightBox.connect('child-added', () => this._syncIdle());
        log('wb-panel-tweak: 已启用，搬入 ' + this._moved.length + ' 个托盘指示器');
    }

    disable() {
        if (this._idleId) {
            GLib.source_remove(this._idleId);
            this._idleId = 0;
        }
        if (this._childAddedId) {
            this._rightBox.disconnect(this._childAddedId);
            this._childAddedId = 0;
        }

        for (const {container, index} of this._moved.reverse()) {
            try {
                if (container.get_parent() === this._statusBox)
                    this._statusBox.remove_child(container);
                container.remove_style_class_name(MOVED_CLASS);
                if (index >= 0)
                    this._rightBox.insert_child_at_index(container, index);
                else
                    this._rightBox.add_child(container);
            } catch (e) {
                log(`wb-panel-tweak: 还原托盘指示器失败: ${e}`);
            }
        }
        this._moved = [];

        this._theme?.unload_stylesheet(this._css);
        this._theme = null;
        this._css = null;
        this._statusBox = null;
    }

    _sync() {
        const moved = moveTrayContainers(this._statusBox);
        for (const item of moved) {
            replaceKeyboardIcon(item.container);
            this._moved.push(item);
        }
    }

    // 新托盘图标是 addToStatusArea 加的：它先 add_child 再登记 statusArea，
    // 在 child-added 回调里马上同步会拿到还没登记的角色名，所以延到下一轮空闲再搬。
    _syncIdle() {
        if (this._idleId)
            return;
        this._idleId = GLib.idle_add(GLib.PRIORITY_DEFAULT_IDLE, () => {
            this._idleId = 0;
            this._sync();
            return GLib.SOURCE_REMOVE;
        });
    }
}
