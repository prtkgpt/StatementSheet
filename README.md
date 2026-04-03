# StatementSheet

**Convert bank statement PDFs into clean, spreadsheet-ready data.**

StatementSheet is an iPhone app for small business owners, freelancers, and bookkeepers. Import a PDF bank statement, review the extracted transactions, fix anything that looks off, and export to CSV — ready for your accountant, Google Sheets, or Excel.

All processing happens on-device. No data leaves your phone.

---

## What's Implemented (MVP)

### Core Flow
- **PDF Import** — Pick a PDF bank statement via the iOS Files picker
- **Text Extraction** — Extracts text directly from PDF using PDFKit
- **OCR Fallback** — If text extraction yields too little data, falls back to Apple Vision for OCR
- **Transaction Parsing** — Detects dates, descriptions, amounts, debit/credit type, and balances
- **Statement Metadata** — Detects account name, statement period, opening/closing balances
- **Review Screen** — Browse all transactions, search, filter (All/Flagged/Debits/Credits), sort by date or amount
- **Inline Editing** — Tap any transaction to edit date, description, amount, type, and notes
- **Flag/Delete** — Swipe to flag for review or delete bad rows
- **Confidence Scores** — Each transaction has a confidence score; low-confidence rows are highlighted
- **Duplicate Detection** — Automatically flags possible duplicate transactions
- **Reconciliation Check** — If opening/closing balances are detected, verifies transaction totals match
- **CSV Export** — Export clean CSV with business-friendly file names (e.g., `chase_checking_2024_01_transactions.csv`)
- **Share Sheet** — Native iOS share sheet for sending exports anywhere
- **History** — All imported statements are persisted via SwiftData with full transaction data
- **Onboarding** — Clean 3-step onboarding explaining the import → review → export flow
- **Settings** — Version info, privacy note, export format roadmap

### Architecture
- **SwiftUI** with `@Observable` (iOS 17+)
- **MVVM** — Clean separation of Views, ViewModels, Services
- **SwiftData** — Local persistence for statement history
- **Protocol-based parsing** — `StatementParser` protocol with `GenericBankStatementParser` and `OCRStatementParser`
- **Protocol-based export** — `ExportService` protocol with `CSVExportService` working, XLSX and Google Sheets stubbed
- **`ParsingCoordinator`** — Orchestrates text extraction → OCR fallback strategy

---

## Project Structure

```
StatementSheet/
├── App/
│   ├── StatementSheetApp.swift        # App entry point, SwiftData container
│   └── RootView.swift                 # Onboarding gate + tab navigation
├── Models/
│   ├── TransactionRow.swift           # SwiftData model for individual transactions
│   ├── ImportedStatement.swift        # SwiftData model for imported statements
│   └── ParserResult.swift             # Parser output, issues, export formats
├── ViewModels/
│   ├── HomeViewModel.swift            # Home screen state
│   ├── ImportViewModel.swift          # Import flow + parsing orchestration
│   ├── ReviewViewModel.swift          # Transaction filtering, sorting, reconciliation
│   └── ExportViewModel.swift          # Export format selection + file generation
├── Views/
│   ├── Onboarding/OnboardingView.swift
│   ├── Home/HomeView.swift
│   ├── Home/RecentStatementsView.swift
│   ├── Import/ImportFlowView.swift
│   ├── Parsing/ParsingProgressView.swift
│   ├── Review/StatementReviewView.swift
│   ├── Review/EditTransactionView.swift
│   ├── Export/ExportView.swift
│   ├── Settings/SettingsView.swift
│   └── Components/
│       ├── TransactionRowView.swift
│       └── SharedComponents.swift     # StatBadge, ConfidenceBadge, FilterChip, ErrorBanner, ShareSheet
├── Services/
│   ├── Parser/
│   │   ├── StatementParser.swift      # Protocol + ParsingCoordinator
│   │   ├── GenericBankStatementParser.swift  # Multi-format text parser
│   │   └── OCRStatementParser.swift   # Vision framework OCR fallback
│   ├── Export/
│   │   ├── ExportService.swift        # Protocol + ExportManager
│   │   ├── CSVExportService.swift     # Working CSV export
│   │   ├── XLSXExportService.swift    # Stub for future Excel export
│   │   └── GoogleSheetsExportService.swift  # Stub for future Sheets API
│   └── Persistence/
│       └── PersistenceService.swift   # SwiftData CRUD operations
├── Utilities/
│   └── Extensions.swift               # Currency formatting, date helpers
├── Resources/
│   └── Assets.xcassets/               # App icon, accent color
└── Preview Content/
    └── SampleData.swift               # Realistic sample transactions for previews
```

---

## How to Run

1. Open `StatementSheet.xcodeproj` in Xcode 15+
2. Select an iPhone simulator or device (iOS 17+)
3. Build and run (Cmd+R)

**Requirements:**
- Xcode 15.0+
- iOS 17.0+ deployment target
- Swift 5.9+

> **Note:** The `.xcodeproj` uses automatic file discovery. If Xcode doesn't pick up all Swift files, create a new Xcode project with the same name and drag the `StatementSheet/` source folder in, or use "Add Files to Project" to include all `.swift` files.

---

## Assumptions

- **US-centric date formats** — The parser prioritizes MM/DD/YYYY formats. International formats (DD/MM/YYYY) are supported but may need tuning for specific banks.
- **English language** — Statement keywords (e.g., "Opening Balance", "Statement Period") are matched in English.
- **Single currency** — MVP assumes USD formatting. Currency detection can be added later.
- **Standard statement layouts** — The generic parser handles statements where transactions appear as date-prefixed lines with amounts. Highly non-standard layouts may need bank-specific parsers.
- **One PDF at a time** — MVP processes one file per import. Multi-file batch import is a v2 feature.

---

## Limitations

- **No XLSX export yet** — Stubbed and ready for implementation with a library like CoreXLSX
- **No Google Sheets integration** — Architecture is ready but requires Google Sign-In SDK and Sheets API integration
- **Generic parser only** — No bank-specific parsers yet (Chase, BofA, Wells Fargo, etc.)
- **No multi-page table continuations** — If a transaction description wraps across lines, it may be parsed as a separate incomplete row
- **No batch import** — One PDF at a time in MVP
- **OCR accuracy** — Depends on scan quality; low-resolution scans may produce poor results
- **No iCloud sync** — Data is local to the device

---

## Key Parser Decisions

1. **Text-first, OCR-fallback** — PDFKit text extraction is fast and accurate for digital PDFs. OCR is only used when text extraction yields insufficient data (<100 characters).

2. **Date-anchored line detection** — Transaction lines are identified by starting with a date pattern. This is the most reliable heuristic across bank formats.

3. **Multi-amount handling** — When a line has multiple dollar amounts, the parser uses heuristics: negative values indicate debits, the last amount is likely the running balance.

4. **Confidence scoring** — Each transaction gets a 0.0–1.0 confidence score based on whether date, amount, and description were successfully parsed. Scores below 0.7 are flagged.

5. **Duplicate detection** — Transactions with identical date + amount + description are flagged as possible duplicates.

6. **Extensible architecture** — The `StatementParser` protocol makes it straightforward to add bank-specific parsers that handle known formats more accurately.

---

## What to Build Next (v2)

### High Priority
- **Bank-specific parsers** — Chase, Bank of America, Wells Fargo, Capital One parsers for higher accuracy
- **XLSX export** — Using CoreXLSX or similar library
- **Multi-line transaction handling** — Merge wrapped descriptions with the parent transaction
- **Batch import** — Process multiple PDFs in one session
- **Category detection** — Auto-categorize transactions (rent, utilities, payroll, etc.)

### Medium Priority
- **Google Sheets export** — OAuth 2.0 + Sheets API direct upload
- **iCloud sync** — Persist statement history across devices
- **Statement templates** — Remember which parser worked for a bank and reuse it
- **PDF preview** — Show the original PDF alongside extracted data for verification
- **Dark mode refinement** — Custom color palette for dark mode

### Nice to Have
- **Multi-currency support** — Detect and format non-USD currencies
- **Trends/analytics** — Show spending trends across multiple statements
- **Receipt matching** — Match transactions to receipt photos
- **QuickBooks/Xero export** — Direct accounting software integration
- **iPad layout** — Side-by-side PDF + transactions view
- **Widgets** — Recent import status on home screen
