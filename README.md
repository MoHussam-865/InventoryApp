# 📦 Inventory & Invoice Manager

A desktop application built with **Flutter**, designed to provide a simple and fast tool for managing products and issuing invoices. The app focuses on an offline-first approach with a minimalist, anxiety-reducing UI.

## ✨ Key Features
* **Infinite Nested Categories:** Products can be organized into dynamic, infinitely deep category trees (e.g., Electronics > Computers > Laptops) using a self-referencing database structure.
* **Fast Point of Sale (POS):** A dedicated screen to add products to the "cart" with a single click and automatically calculate totals.
* **Invoice Generation & Printing:** Create PDF invoices that can be printed directly or saved locally.
* **Inventory Tracking:** Automatically deduct sold quantities from the main stock.
* **Soft-Delete:** Hide deleted products and categories instead of permanently removing them to maintain the integrity of old invoices and historical data.

---

## 🛠️ Tech Stack & Dependencies

These packages were selected to ensure maximum speed and minimal complexity:

* **[drift](https://pub.dev/packages/drift):** A reactive, type-safe local database (SQLite) for robust offline data storage.
* **[flutter_riverpod](https://pub.dev/packages/flutter_riverpod):** For state management and seamlessly connecting data across different screens.
* **[pdf](https://pub.dev/packages/pdf):** To programmatically draw and build the invoice structure in PDF format.
* **[printing](https://pub.dev/packages/printing):** To display an interactive print preview and send invoices directly to the printer.

---

## 🗄️ Database Schema

The app relies on a relational database structured into 4 main tables, utilizing an Adjacency List model for flexible categorization:

### 1. `Categories` Table (Self-Referencing)
| Field Name | Type | Description |
| :--- | :--- | :--- |
| `id` | Integer | Unique Identifier (Primary Key) |
| `parent_id` | Integer | Links to another Category's `id` (Foreign Key). If `NULL`, it is a root category. |
| `name` | Text | Name of the category (e.g., Electronics, Laptops) |

### 2. `Products` Table
| Field Name | Type | Description |
| :--- | :--- | :--- |
| `id` | Integer | Unique Identifier (Primary Key) |
| `category_id` | Integer | Links the product to its specific node in the `Categories` table (Foreign Key) |
| `name` | Text | Product Name |
| `price` | Real | Unit selling price |
| `stock_quantity` | Integer | Available quantity in stock |
| `is_active` | Boolean | Product status (True for visible, False for soft-deleted/hidden) |

### 3. `Invoices` Table
| Field Name | Type | Description |
| :--- | :--- | :--- |
| `id` | Integer | Invoice Number (Primary Key) |
| `client_name` | Text | Client Name (Optional) |
| `date` | DateTime | Date and time the invoice was issued |
| `total_amount` | Real | Total value of the invoice |

### 4. `Invoice_Items` Table
| Field Name | Type | Description |
| :--- | :--- | :--- |
| `id` | Integer | Unique Identifier (Primary Key) |
| `invoice_id` | Integer | Links the item to its specific Invoice (Foreign Key) |
| `product_name` | Text | Product name at the time of sale (prevents old invoices from altering if the name is changed later) |
| `product_id` | Integer | Links the product to its specific node in the `Products` table (Foreign Key) |
| `unit_price` | Real | Unit price at the time of sale |
| `quantity` | Integer | Quantity sold |
| `sub_total` | Real | Subtotal (Quantity × Unit Price) |

---

## 🚀 Getting Started

1. Make sure you have the Flutter SDK installed with desktop support enabled.
2. Clone this repository.

   ```bash
   git clone https://github.com/MoHussam-865/InventoryApp.git

3. Fetch the dependencies by running:
   ```bash
   flutter pub get