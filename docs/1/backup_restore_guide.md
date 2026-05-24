# Local Database Backup and Restore Guide

Date: 2026-05-24
Applies to: InventoryApp desktop builds

## Database Location

The app stores SQLite data in the platform application-support directory using:

- File name: `inventory_app.sqlite`
- Source: `lib/data/database/app_database.dart` (`_openConnection()`)

On Windows this is typically under a user AppData roaming path for the app identity.

## Backup Procedure

1. Close the application completely.
2. Locate `inventory_app.sqlite` in the app support folder.
3. Copy the file to a safe backup location.
4. Optionally include timestamped naming, for example:
   - `inventory_app_2026-05-24.sqlite`

## Restore Procedure

1. Close the application completely.
2. Locate the current `inventory_app.sqlite` file.
3. Rename the current file as a safety snapshot, for example:
   - `inventory_app_before_restore.sqlite`
4. Copy your backup file into the same folder.
5. Rename backup file to `inventory_app.sqlite`.
6. Reopen the application and verify categories/products/invoices load correctly.

## Safety Notes

- Always restore with the app closed to avoid file locks/corruption.
- Keep at least one previous backup before overwriting current data.
- If a restore fails, revert to your snapshot copy.

## Validation After Restore

Run a quick smoke check:

1. Open Inventory screen and verify category tree/product list.
2. Open POS screen and verify product search/cart behavior.
3. Open Invoices screen and verify invoice list/detail rendering.
