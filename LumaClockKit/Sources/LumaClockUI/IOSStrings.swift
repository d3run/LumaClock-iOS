import Foundation
#if canImport(LumaClockCore)
import LumaClockCore
#endif

/// Copy that only exists on iOS: tabs, Live Activity, widgets and the phone-sized
/// variants of shared strings. Shared desktop copy still comes from `L10n`.
extension L10n {
    // MARK: - Tabs & chrome

    public var tabClock: String { pick("Clock", "时钟") }
    public var tabMore: String { pick("More", "更多") }
    public var iosTagline: String { pick("Clock · Widgets · Live Activity", "时钟 · 小组件 · 实时活动") }
    public var iosSectionPreview: String { pick("Preview", "预览") }
    public var iosSectionLook: String { pick("Look", "样式") }

    // MARK: - Clock tab

    public var iosBackdrop: String { pick("Backdrop", "衬底") }
    public var iosCurrentLook: String { pick("Current Look", "当前样式") }
    public var iosLiveActivity: String { pick("Live Activity", "实时活动") }
    public var iosLiveActivitySubtitle: String {
        pick("Keep a ticking clock on the Lock Screen and in the Dynamic Island.",
             "在锁定屏幕与灵动岛上显示逐秒跳动的时钟。")
    }
    public var iosStartLiveActivity: String { pick("Start Live Activity", "开始实时活动") }
    public var iosStopLiveActivity: String { pick("End Live Activity", "结束实时活动") }
    public var iosLiveActivityUnavailable: String {
        pick("Live Activities are turned off in Settings.", "实时活动已在系统设置中关闭。")
    }
    public var iosLiveActivityActive: String { pick("Running", "进行中") }
    public var iosLiveActivityIdle: String { pick("Off", "未开启") }
    public var iosWidgetSection: String { pick("Widgets", "小组件") }
    public var iosWidgetHint: String {
        pick("Long-press the Home Screen or Lock Screen, choose Edit Widgets, then add LumaClock. Pick any style from the widget’s Edit menu; the backdrop follows the system light or dark setting.",
             "长按主屏幕或锁定屏幕，选择「编辑小组件」并添加 LumaClock；在小组件的编辑菜单里可切换任意样式，衬底会跟随系统的浅色 / 深色设置。")
    }
    public var iosStyleEditorHint: String {
        pick("Saves the current colors, typeface, size and background.",
             "会保存当前的颜色、字体、字号与背景。")
    }
    public func iosDeleteStyleTitle(_ name: String) -> String {
        pick("Delete “\(name)”?", "删除“\(name)”？")
    }
    public var iosDeleteStyleMessage: String {
        pick("The clock keeps its current look.", "时钟会保留当前外观。")
    }
    public var iosDelete: String { pick("Delete", "删除") }
    public var iosApply: String { pick("Apply", "应用") }
    public var iosNoSavedStyles: String {
        pick("No saved styles yet. Tune a look you like, then save it here.",
             "还没有保存的样式。调出喜欢的外观后保存在这里。")
    }
    public var iosHomeScreen: String { pick("Home Screen", "主屏幕") }
    public var iosLockScreen: String { pick("Lock Screen", "锁定屏幕") }
    public var iosLiveActivityBadge: String { pick("Dynamic Island", "灵动岛") }

    // MARK: - Appearance

    public var iosTextColorHint: String {
        pick("Tap a swatch to recolor digits, date and AM / PM.", "点按色块即可更改数字、日期与 AM / PM 的颜色。")
    }
    public var iosCustomSwatch: String { pick("Custom…", "自定义…") }
    public var iosRecentColors: String { pick("Recently Used", "最近使用") }
    public var iosColorEditorTitle: String { pick("Custom Color", "自定义颜色") }
    public var iosUseColor: String { pick("Use Color", "使用此颜色") }
    public var iosBackgroundHint: String {
        pick("Transparent shows only type and light; Glass adds a frosted pill; Solid fills it with a flat card.",
             "透明只保留文字与光影；毛玻璃增加一层柔和的胶囊底；纯色则填充一张实色卡片。")
    }
    public var iosTintHint: String {
        pick("Tint strength blends the fill with the background; opacity scales the whole clock.",
             "着色强度控制底色的浓淡；不透明度缩放整个时钟。")
    }

    // MARK: - Typography

    public var iosSystemFontSubtitle: String {
        pick("Choose from every font installed on this iPhone", "从本机安装的所有字体中选择")
    }
    public var iosTypographyHint: String {
        pick("Widgets and the Live Activity use the same typeface.", "小组件与实时活动会同步使用同一字体。")
    }
    public var iosUseCuratedFonts: String { pick("Use Preset Typeface", "改用预设字体") }
    public var iosRecentFontsHint: String {
        pick("Tap to switch back · long-press to remove", "点击切换回来 · 长按可移除")
    }
    public var iosSizeHint: String {
        pick("The clock face scales proportionally at every size.", "时钟会随字号等比例缩放。")
    }

    // MARK: - Time

    public var iosTimeHint: String {
        pick("Widgets and the Live Activity tick every second, even while the phone is locked. Their backdrop follows the system light or dark setting.",
             "小组件与实时活动都会逐秒跳动，锁屏时也照常走时；它们的衬底会跟随系统的浅色 / 深色设置。")
    }
    public var iosFormat24Description: String {
        pick("For example 19:22:27 — compact and direct, ideal for most phones and watch faces.",
             "例如 19:22:27，紧凑直观，适合大多数场景。")
    }
    public var iosFormat12Description: String {
        pick("For example 7:22:27 PM — noon and midnight correctly show as 12, with an AM / PM marker.",
             "例如 7:22:27 PM，正午与午夜会正确显示为 12，并附带 AM / PM 标记。")
    }

    // MARK: - More

    public var iosAboutDescription: String {
        pick("A quiet little clock for your iPhone. Tune colors, type and glow, then keep time on your Home Screen, Lock Screen and Dynamic Island.",
             "一只安静停在 iPhone 上的小时钟。随心调整颜色、字体与辉光，并让它出现在主屏幕、锁定屏幕与灵动岛上。")
    }
    public var iosResetMessage: String {
        pick("Appearance, typography and time format return to their original values. Your language choice, saved custom colors and saved styles are kept.",
             "外观、字体与时间格式都会恢复为初始值，语言选择、已保存的自定义颜色与已保存的样式也会保留。")
    }
    public var iosMadeFor: String { pick("LumaClock for iOS", "LumaClock iOS 版") }
    public var iosWidgetDescription: String {
        pick("LumaClock on your Home Screen, Lock Screen and Dynamic Island.",
             "把 LumaClock 放到主屏幕、锁定屏幕与灵动岛上。")
    }
    public var iosWidgetStyleTitle: String { pick("Style", "样式") }
    public var iosWidgetUseCurrent: String { pick("Current Look", "当前样式") }

    // MARK: - Lock Screen / Live Activity

    public var iosLockScreenDate: String { pick("Date", "日期") }
}
