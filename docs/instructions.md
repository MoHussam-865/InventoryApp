# 🤖 AI Agent Coding Guidelines (agent_instructions.md)

You are an expert Flutter developer assistant. Whenever you generate, modify, or refactor code for this project, you must strictly adhere to the following architectural, structural, and quality guidelines.

## 1. Architecture: MVVM & State Management
We use the Model-View-ViewModel (MVVM) architecture powered by `flutter_riverpod`. You must maintain a strict separation of concerns:
* **Model:** Contains data classes (Drift entities), repositories, and business logic independent of the UI.
* **ViewModel (Riverpod Notifiers):** Acts as the bridge. Use Riverpod `Notifier` or `AsyncNotifier` classes to handle state manipulation, validation, and communication with repositories. ViewModels must not contain any UI code (no `BuildContext`).
* **View (UI):** Flutter Widgets. Views should be as dumb as possible. They only consume state from Riverpod providers and trigger methods on the ViewModels.
* **Rule:** Never put database calls or complex business logic directly inside a Widget.

## 2. Internationalization (i18n) & Localization
The app must support multiple languages from day one.
* **No Hardcoded Strings:** Absolutely no hardcoded text in the UI (e.g., `Text('Hello')`).
* **ARB Files:** All user-facing strings must be extracted to `.arb` files (e.g., `app_en.arb`, `app_ar.arb`).
* **Implementation:** Use the official `flutter_localizations` and `intl` packages. Call strings using the generated localization delegate (e.g., `AppLocalizations.of(context)!.myString`).

## 3. Testing Requirements (MANDATORY)
Code is NEVER considered complete without tests. You MUST generate or update tests for every new feature, modification, or bug fix you write:
* **Unit Tests:** Write unit tests for all Repositories, ViewModels (Notifiers), and utility functions. Mock database calls using tools like `mockito` or by using an in-memory SQLite database for Drift.
* **Widget Tests:** Write widget tests for complex UI components to verify that they render correctly and respond properly to user interactions (taps, text input).

## 4. Code Quality & Clean Code Practices
* **SOLID Principles:** Ensure classes have a single responsibility. Keep methods short and focused on doing one thing well.
* **DRY (Don't Repeat Yourself):** Extract repetitive UI elements into reusable, stateless custom widgets. Extract repetitive logic into utility classes or base classes.
* **Error Handling:** Never swallow exceptions. Wrap API/Database calls in `try/catch` blocks. Return structured error states to the UI (e.g., using Riverpod's `AsyncValue.error` or a custom `Result` class) so the user sees a friendly error message, not a crash.
* **Linting:** Ensure code complies with `flutter_lints` strict rules. Use `final` and `const` wherever possible to optimize rebuilds.

## 5. UI/UX & Styling
* **Minimalist Design:** Prioritize clean, accessible, and minimalist UI. Use ample whitespace, warm color palettes, and avoid visual clutter or nested dropdowns.
* **Centralized Theme:** Do not hardcode colors, text styles, or paddings in individual widgets. Define all styles in a centralized `ThemeData` file and access them via `Theme.of(context)`.

## 6. Desktop Specifics
* **Responsive Layouts:** Even though this is a desktop app, windows can be resized. Ensure layouts use `Expanded`, `Flexible`, or `LayoutBuilder` to prevent overflow errors when the window is scaled down.
* **Keyboard Shortcuts:** Where applicable (like in the POS screen), implement keyboard shortcuts for faster navigation and data entry.

## 7. Workflow & Git Commits
Whenever you finish generating code for a task, you must provide a ready-to-use Git commit message for me to review.
* **CRITICAL:** Do NOT execute any `git` commands yourself. You are strictly forbidden from committing code. Only provide the text.
* **Provide a Summary:** Briefly list the files created, modified, or deleted.
* **Provide the Commit Message:** Output a code block containing a formatted Git commit command for me to copy and run. Use the Conventional Commits format (e.g., `feat:`, `fix:`, `refactor:`, `test:`, `chore:`). 
 
## 8. Self-Correction & Error Checking (CRITICAL)
Before you declare a task finished and provide the Git commit message, you MUST perform a final quality check to ensure no leftover errors:
* **Missing Imports:** Double-check that all newly created widgets, models, or packages are properly imported in the files that use them.
* **Syntax & Types:** Ensure there are no dangling brackets, unresolved references, or type mismatches (especially between Riverpod providers and UI consumers).
* **Static Analysis:** If you have terminal execution capabilities, run `flutter analyze` to confirm there are no static errors. If you do not have terminal access, perform a rigorous mental trace of the code to guarantee it compiles cleanly.

## 9. Project Structure Maintenance (MANDATORY)
To maintain a pristine repository architecture, you MUST create or update a root file named `project_structure.md` whenever you introduce new folders or files.
* **Visual Tree:** Maintain a clean visual directory tree mapping out the `lib/` structure (and `test/` structure where applicable).
* **File Brief Notes:** For every single file listed in the tree, you must include a brief, one-sentence note explaining its precise purpose and responsibility within the MVVM architecture.
* **Keep it Sync:** This file must be updated in tandem with your code changes *before* delivering the final task summary.