# SplitScan 🧾📱

[**Try it on TestFlight**](https://testflight.apple.com/join/RZDR8j4A)

A SwiftUI iOS app that splits a shared bill. Scan a receipt with the camera or pick a photo, correct anything the scanner got wrong, assign items to people, and see exactly what each person owes, including tax and tip.

Built using **Swift**, **SwiftUI**, **SwiftData**, and Apple's **Vision and VisionKit** frameworks.

---

## 📸 Screenshots

| Receipts | Review | Assign Items | Totals |
|---|---|---|---|
| <img src="screenshots/receipts.png" width="200"> | <img src="screenshots/review.png" width="200"> | <img src="screenshots/assign.png" width="200"> | <img src="screenshots/totals.png" width="200"> |

---

## 🌟 Features

- **Scan Receipts**: Capture with the document camera or choose a photo. Text is recognised on the device.
- **Review Before Saving**: Edit items, tax, tip and the printed total. A status line shows whether they match.
- **Manual Entry**: Add a receipt without scanning.
- **Item Assignment**: Share any item between one or more people.
- **Fair Splitting**: Tax and tip are split in proportion to each person's subtotal. Unassigned items are shown separately.
- **Offline and Private**: Receipts are stored on the device with SwiftData. No account or server.

---

## 🧠 Engineering Highlights

- **No rounding errors**: Money is stored as whole paise (`Int`) and split using the largest remainder method, so shares always add up to the exact amount.
- **Handling OCR errors**: Vision can misread `₹` as a digit or another symbol. The app repairs a price only when there is exactly one correction that matches the printed total.
- **Draft until saved**: A scanned receipt is inserted into the database only when you tap Save.

---

## 🛠️ Tech Stack

- **Language**: Swift
- **UI Framework**: SwiftUI (iOS 17.6+)
- **Persistence**: SwiftData
- **Scanning**: Vision, VisionKit, PhotosUI
- **Testing**: XCTest (money parsing, receipt parser, split calculator, total check)

---

## ⚠️ Limitations

- Amounts are shown in Indian rupees (₹).
- Scanning works best on clear, straight, printed receipts. Always check the review screen.

---

## 🔒 Links

[Privacy Policy](PRIVACY.md) · [Support](SUPPORT.md)
