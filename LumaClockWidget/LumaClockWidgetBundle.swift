import SwiftUI
import WidgetKit

@main
struct LumaClockWidgetBundle: WidgetBundle {
    var body: some Widget {
        ClockWidget()
        ClockLiveActivity()
    }
}
