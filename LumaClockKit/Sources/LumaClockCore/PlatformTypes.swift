import CoreGraphics
import Foundation
import SwiftUI

#if canImport(UIKit)
import UIKit
public typealias PlatformFont = UIFont
public typealias PlatformFontWeight = UIFont.Weight
public typealias PlatformColor = UIColor
#elseif canImport(AppKit)
import AppKit
public typealias PlatformFont = NSFont
public typealias PlatformFontWeight = NSFont.Weight
public typealias PlatformColor = NSColor
#endif
