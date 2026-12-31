import SwiftUI
import UniformTypeIdentifiers



// MARK: insert: .onReceive(NotificationCenter.default.publisher(for: .keyPressed)) { keys in keyboard(keys) }



@available(iOS 15.0, macOS 13.0, *)
public struct TextFieldKey: View {
	
	@Binding public var value: Int
	
	@State private var str = ""
	@FocusState private var isFocused: Bool
	
	public init(value: Binding<Int>) {
		self._value = value
		self._str = State(wrappedValue: value.wrappedValue.description)
	}
	
	static private let numberFormatter: NumberFormatter = {
		let numberFormatter = NumberFormatter()
		numberFormatter.numberStyle = .decimal
		return numberFormatter
	}()
	
	public func filter(_ val: String) {
		let filtered = val.filter { "0123456789".contains($0) }
		value = Int(filtered) ?? 0
		str = value.description
	}
	
	public func change(by num: Int) {
		_value.wrappedValue += num
		str = String(_value.wrappedValue)
	}
	
	
	
	public var body: some View {
		
		Group {
			//			Button(action: { isFocused = false }) {}.keyboardShortcut(.escape, modifiers: [])
			Button(action: { change(by: 10) }) {}
				.keyboardShortcut(.upArrow, modifiers: [.control])
		}
		.opacity(0)
		
		
		TextField("", text: $str)
			.multilineTextAlignment(.center)
			.border(Color.accentColor)
			.focused($isFocused)
			.autocorrectionDisabled()
		//			.onExitCommand { filter(str) ; isFocused = false}
			.onSubmit { filter(str) }
			.onChange(of: str) { newValue in filter(newValue) }
			.onChange(of: value) { newValue in str = String(value) }
			.onReceive(NotificationCenter.default.publisher(for: .keyPressed)) { keys in
				if isFocused {
					guard let event = (keys.object as? Array<KeyboardCodes>) else { return }
					
					if event.contains(._Control) {
						var num = 1
						switch event.first! {
							case .UpArrow: num = 1
							case .DownArrow: num = -1
							case .LeftArrow: num = -(value / 2)
							case .RightArrow: num = value
							case .Escape: filter(str) ; isFocused = false
							default: return
						}
						
						change(by: num)
					}
					
				}
			}
	}
	
	
}





#if os(iOS) && !targetEnvironment(macCatalyst)

import UIKit

@available(iOS 13.0, *)
public struct KeyObserverView: UIViewControllerRepresentable {
	
	public typealias UIViewControllerType = KeyObserver

	public init() { }
	
	public func makeUIViewController(context: Context) -> KeyObserver { KeyObserver() }
	
	public func updateUIViewController(_ uiViewController: KeyObserver, context: Context) { }
	
}

public class KeyObserver: UIViewController {
	
	override public func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
	
		UniKeyPressController.keySend(fromIOS: presses, with: event)
		
		super.pressesBegan(presses, with: event)
	}
}

#endif








public extension Notification.Name {
	static let keyPressed = Notification.Name("keyPressed")
}


public class UniKeyPressController {
	
#if os(iOS) && !targetEnvironment(macCatalyst)
	static func keySend(fromIOS presses: Set<UIPress>, with event: UIPressesEvent?) {
		
		guard let button = KeyboardCodes.iosKey(UInt(presses.first?.key?.keyCode.rawValue ?? 0)) else { return }
		
		var buttonset: Array<KeyboardCodes> = [button]
		buttonset.append(contentsOf: KeyboardCodes.modifierArray(from: UInt(presses.first?.key?.modifierFlags.rawValue ?? 0) ) )
		
		NotificationCenter.default.post(name: .keyPressed, object: buttonset )
				print(presses.first?.key)
				buttonset.map { print($0, terminator: " ") }
		
	}
	
#elseif os(macOS) && !targetEnvironment(macCatalyst)
	public static func keySend(fromMAC event: NSEvent) {
		
		guard let button = KeyboardCodes.init(rawValue: UInt(event.keyCode)) else { return }
		
		var buttonset: Array<KeyboardCodes> = [button]
		buttonset.append(contentsOf: KeyboardCodes.modifierArray(from: UInt(event.modifierFlags.rawValue)))
		
		NotificationCenter.default.post(name: .keyPressed, object: buttonset )
		buttonset.forEach { print($0, terminator: " ") }
	}
#endif
	
}

	

public enum KeyboardCodes: UInt, CaseIterable, RawRepresentable {
	
	public typealias RawValue = UInt
	
	static let ModifiersList: Array<Self> = [ ._CapsLock, ._Shift, ._Control, ._Option, ._Command, ._NumericPad, ._Help, ._Function ]
	
	static func modifierArray(from modifierFlags: UInt) -> [Self] {
		var modifiers: Array<Self> = []
		for flag in Self.ModifiersList where modifierFlags & flag.rawValue != 0 {
			modifiers.append(flag)
		}
		return modifiers
	}
	
	//	init(safe value: UInt16) {
	//		guard value < 127 else { self = .Unknown ; return }
	//		self = Self.init(rawValue: value)!
	//	}
	
	case Unknown         = 0xFFFF
	
	case _CapsLock        = 65536    // 1 << 16
	case _Shift           = 131072   // 1 << 17
	case _Control         = 262144   // 1 << 18
	case _Option          = 524288   // 1 << 19
	case _Command         = 1048576  // 1 << 20
	case _NumericPad      = 2097152  // 1 << 21
	case _Help            = 4194304  // 1 << 22
	case _Function        = 8388608  // 1 << 23
	
	case Zero            = 29
	case One             = 18
	case Two             = 19
	case Three           = 20
	case Four            = 21
	case Five            = 23
	case Six             = 22
	case Seven           = 26
	case Eight           = 28
	case Nine            = 25
	
	case A               = 0
	case B               = 11
	case C               = 8
	case D               = 2
	case E               = 14
	case F               = 3
	case G               = 5
	case H               = 4
	case I               = 34
	case J               = 38
	case K               = 40
	case L               = 37
	case M               = 46
	case N               = 45
	case O               = 31
	case P               = 35
	case Q               = 12
	case R               = 15
	case S               = 1
	case T               = 17
	case U               = 32
	case V               = 9
	case W               = 13
	case X               = 7
	case Y               = 16
	case Z               = 6
	
	case SectionSign     = 10
	case Grave           = 50
	case Minus           = 27
	case Equal           = 24
	case LeftBracket     = 33
	case RightBracket    = 30
	case Semicolon       = 41
	case Quote           = 39
	case Comma           = 43
	case Period          = 47
	case Slash           = 44
	case Backslash       = 42
	
	case Keypad0         = 82
	case Keypad1         = 83
	case Keypad2         = 84
	case Keypad3         = 85
	case Keypad4         = 86
	case Keypad5         = 87
	case Keypad6         = 88
	case Keypad7         = 89
	case Keypad8         = 91
	case Keypad9         = 92
	case KeypadDecimal   = 65
	case KeypadMultiply  = 67
	case KeypadPlus      = 69
	case KeypadDivide    = 75
	case KeypadMinus     = 78
	case KeypadEquals    = 81
	case KeypadClear     = 71
	case KeypadEnter     = 76
	
	case Space           = 49
	case Return          = 36
	case Tab             = 48
	case Delete          = 51
	case ForwardDelete   = 117
	case Linefeed        = 52
	case Escape          = 53
	
//	case Command         = 55
//	case Shift           = 56
//	case CapsLock        = 57
//	case Option          = 58
//	case Control         = 59
//	case RightShift      = 60
//	case RightOption     = 61
//	case RightControl    = 62
//	case Function        = 63
	
	case F1              = 122
	case F2              = 120
	case F3              = 99
	case F4              = 118
	case F5              = 96
	case F6              = 97
	case F7              = 98
	case F8              = 100
	case F9              = 101
	case F10             = 109
	case F11             = 103
	case F12             = 111
	case F13             = 105
	case F14             = 107
	case F15             = 113
	case F16             = 106
	case F17             = 64
	case F18             = 79
	case F19             = 80
	case F20             = 90
	case VolumeUp        = 72
	case VolumeDown      = 73
	case Mute            = 74
	case Help_Insert     = 114
	
	case Home            = 115
	case End             = 119
	case PageUp          = 116
	case PageDown        = 121
	case LeftArrow       = 123
	case RightArrow      = 124
	case DownArrow       = 125
	case UpArrow         = 126
	
	
	static func iosKey(_ key: UInt) -> Self? {
		switch key {
			case 4: return .A
			case 5: return .B
			case 6: return .C
			case 7: return .D
			case 8: return .E
			case 9: return .F
			case 10: return .G
			case 11: return .H
			case 12: return .I
			case 13: return .J
			case 14: return .K
			case 15: return .L
			case 16: return .M
			case 17: return .N
			case 18: return .O
			case 19: return .P
			case 20: return .Q
			case 21: return .R
			case 22: return .S
			case 23: return .T
			case 24: return .U
			case 25: return .V
			case 26: return .W
			case 27: return .X
			case 28: return .Y
			case 29: return .Z
			 
			case 30: return .One
			case 31: return .Two
			case 32: return .Three
			case 33: return .Four
			case 34: return .Five
			case 35: return .Six
			case 36: return .Seven
			case 37: return .Eight
			case 38: return .Nine
			case 100: return .Zero

		
//			case 49: return .Backslash
//			case 48: return .Comma
//			case keyboardComma
//			case 54: return
//			case keyboardEqualSign
//			case 46: return
//			case keyboardHyphen
//			case 45: return
//			case keyboardNonUSBackslash
//			case 100: return
//			case keyboardNonUSPound
//			case 50: return
//			case keyboardOpenBracket
//			case 47.
//			case keyboardPeriod
//			case 55: return
//			case keyboardQuote
//			case 52: return
//			case keyboardSemicolon
//			case 51: return
//			case keyboardSeparator
//			case 159: return
//			case keyboardSlash
//			case 56: return
//			case keyboardSpacebar
//			case 44: return .Space

//				 Modifier keys
//			case keyboardCapsLock
//			case 57.
//			case keyboardLeftAlt
//			case 226.
//			case keyboardLeftControl
//			case 224.
//			case keyboardLeftShift
//			case 225.
//			case keyboardLockingCapsLock
//			case 130.
//			case keyboardLockingNumLock
//			case 131.
//			case keyboardLockingScrollLock
//			case 132.
//			case keyboardRightAlt
//			case 230.
//			case keyboardRightControl
//			case 228.
//			case keyboardRightShift
//			case 229.
//			case keyboardScrollLock
//			case 71.
//
//				 Navigation keys
			case 79: return .RightArrow
		 case 80: return .LeftArrow
		 case 81: return .DownArrow
		 case 82: return .UpArrow

//			case keyboardPageUp
//			case 75.
//			case keyboardPageDown
//			case 78.
//			case keyboardHome
//			case 74.
//			case keyboardEnd
//			case 77.
//			case keyboardDeleteForward
//			case 76.
//			case keyboardDeleteOrBackspace
//			case 42.
//			case keyboardEscape
//			case 41.
//			case keyboardInsert
//			case 73.
//			case keyboardReturn
			case 158: return .Space
//			case keyboardTab
//			case 43.
//
//				 Function keys
//			case keyboardF1
//			case 58.
//			case keyboardF2
//			case 59.
//			case keyboardF3
//			case 60.
//			case keyboardF4
//			case 61.
//			case keyboardF5
//			case 62.
//			case keyboardF6
//			case 63.
//			case keyboardF7
//			case 64.
//			case keyboardF8
//			case 65.
//			case keyboardF9
//			case 66.
//			case keyboardF10
//			case 67.
//			case keyboardF11
//			case 68.
//			case keyboardF12
//			case 69.
//			case keyboardF13
//			case 104.
//			case keyboardF14
//			case 105.
//			case keyboardF15
//			case 106.
//			case keyboardF16
//			case 107.
//			case keyboardF17
//			case 108.
//			case keyboardF18
//			case 109.
//			case keyboardF19
//			case 110.
//			case keyboardF20
//			case 111.
//			case keyboardF21
//			case 112.
//			case keyboardF22
//			case 113.
//			case keyboardF23
//			case 114.
//			case keyboardF24
//			case 115.
//			Keypad keys
//			case keypad0
//			case 98.
//			case keypad1
//			case 89.
//			case keypad2
//			case 90.
//			case keypad3
//			case 91.
//			case keypad4
//			case 92.
//			case keypad5
//			case 93.
//			case keypad6
//			case 94.
//			case keypad7
//			case 95.
//			case keypad8
//			case 96.
//			case keypad9
//			case 97.
//			case keypadAsterisk
//			case 85.
//			case keypadComma
//			case 133.
//			case keypadEnter
//			case 88.
//			case keypadEqualSign
//			case 103.
//			case keypadEqualSignAS400
//			case 134.
//			case keypadHyphen
//			case 86.
//			case keypadNumLock
//			case 83.
//			case keypadPeriod
//			case 99.
//			case keypadPlus
//			case 87.
//			case keypadSlash
//			case 84.
//			Media keys
//			case keyboardPause
//			case 72.
//			case keyboardStop
//			case 120.
//			case keyboardMute
//			case 127.
//			case keyboardVolumeUp
//			case 128.
//			case keyboardVolumeDown
//			case 129.
//
			default: return nil
		 
		}
	}
	
}
