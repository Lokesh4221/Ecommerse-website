import tkinter as tk
from tkinter import messagebox, ttk, simpledialog
import mysql.connector
import re

# Connect to MySQL
conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password="1234567890",
    database="EcommerceDB"
)
cursor = conn.cursor()

# Root window
root = tk.Tk()
root.title("🛍️ E-commerce DBMS GUI")
root.geometry("870x630")
root.configure(bg="#f0f0f0")

# ---------- Section: Add Customer ----------
frame_customer = tk.LabelFrame(root, text="👤 Add Customer", padx=10, pady=10, bg="white", fg="black", bd=2, relief="groove")
frame_customer.place(x=10, y=10, width=420, height=230)

labels = ["First Name", "Last Name", "Email", "Password", "Phone", "Address"]
entries = {}

for idx, label in enumerate(labels):
    tk.Label(frame_customer, text=label, bg="white", anchor="w").grid(row=idx, column=0, sticky="w")
    ent = tk.Entry(frame_customer, width=30)
    ent.grid(row=idx, column=1, padx=5, pady=2)
    entries[label] = ent

def add_customer():
    """
    Adds a new customer to the database after validating inputs.
    """
    data = [entries[label].get() for label in labels]
    # Check for empty fields
    if any(not d.strip() for d in data):
        messagebox.showerror("Invalid Input", "All fields are required.")
        return
    # Validate email
    if not re.fullmatch(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$', data[2]):
        messagebox.showerror("Invalid Email", "Please enter a valid email address.")
        return
    # Validate phone
    if not re.fullmatch(r'^[6-9][0-9]{9}$', data[4]):
        messagebox.showerror("Invalid Phone", "Phone must be 10 digits starting with 6-9.")
        return
    try:
        cursor.execute("""
            INSERT INTO Customer (first_name, last_name, email, password, phone_no, address)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, tuple(data))
        conn.commit()
        messagebox.showinfo("Success", "Customer added!")
        # Clear entries
        for ent in entries.values():
            ent.delete(0, tk.END)
    except mysql.connector.Error as err:
        messagebox.showerror("Error", f"Database error: {err}")

tk.Button(frame_customer, text="Add Customer", command=add_customer, bg="#007acc", fg="white").grid(row=6, column=1, pady=5)

# ---------- Section: Add Product ----------
frame_product = tk.LabelFrame(root, text="📦 Add Product", padx=10, pady=10, bg="white", fg="black", bd=2, relief="groove")
frame_product.place(x=440, y=10, width=420, height=230)

product_labels = ["Name", "Description", "Price", "Stock Qty", "Category ID"]
product_entries = {}

for idx, label in enumerate(product_labels):
    tk.Label(frame_product, text=label, bg="white", anchor="w").grid(row=idx, column=0, sticky="w")
    ent = tk.Entry(frame_product, width=30)
    ent.grid(row=idx, column=1, padx=5, pady=2)
    product_entries[label] = ent

def add_product():
    """
    Adds a new product to the database after validating inputs.
    """
    data = [product_entries[label].get() for label in product_labels]
    # Check for empty fields
    if any(not d.strip() for d in data):
        messagebox.showerror("Invalid Input", "All fields are required.")
        return
    # Validate price
    try:
        price = float(data[2])
        if price <= 0:
            raise ValueError
    except ValueError:
        messagebox.showerror("Invalid Price", "Price must be a positive number.")
        return
    # Validate stock quantity
    try:
        stock = int(data[3])
        if stock < 0:
            raise ValueError
    except ValueError:
        messagebox.showerror("Invalid Stock", "Stock quantity must be a non-negative integer.")
        return
    # Validate category ID
    try:
        cat_id = int(data[4])
    except ValueError:
        messagebox.showerror("Invalid Category ID", "Category ID must be an integer.")
        return
    try:
        cursor.execute("""
            INSERT INTO Product (name, description, price, stock_quantity, category_id)
            VALUES (%s, %s, %s, %s, %s)
        """, (data[0], data[1], price, stock, cat_id))
        conn.commit()
        messagebox.showinfo("Success", "Product added!")
        # Clear entries
        for ent in product_entries.values():
            ent.delete(0, tk.END)
    except mysql.connector.Error as err:
        messagebox.showerror("Error", f"Database error: {err}")

tk.Button(frame_product, text="Add Product", command=add_product, bg="#007acc", fg="white").grid(row=5, column=1, pady=5)

# ---------- Section: Manage & View ----------
frame_tools = tk.LabelFrame(root, text="📊 Manage & View", padx=10, pady=10, bg="white", fg="black", bd=2, relief="groove")
frame_tools.place(x=10, y=250, width=850, height=360)

output_box = tk.Text(frame_tools, height=12, width=110, bg="#f8f8f8", fg="black", font=("Courier New", 10))
output_box.grid(row=0, column=0, columnspan=4, padx=5, pady=5)

def show_customers():
    cursor.execute("SELECT customer_id, first_name, last_name, email FROM Customer")
    records = cursor.fetchall()
    output_box.delete('1.0', tk.END)
    output_box.insert(tk.END, "👤 Customers:\n")
    for row in records:
        output_box.insert(tk.END, f"{row}\n")

def show_products():
    cursor.execute("SELECT product_id, name, price, stock_quantity FROM Product")
    records = cursor.fetchall()
    output_box.delete('1.0', tk.END)
    output_box.insert(tk.END, "📦 Products:\n")
    for row in records:
        output_box.insert(tk.END, f"{row}\n")

def show_stock():
    cursor.execute("SELECT name, stock_quantity FROM Product WHERE stock_quantity > 0")
    records = cursor.fetchall()
    output_box.delete('1.0', tk.END)
    output_box.insert(tk.END, "📦 Products In Stock:\n")
    for row in records:
        output_box.insert(tk.END, f"{row}\n")

def show_orders_by_branch():
    output_box.delete('1.0', tk.END)
    output_box.insert(tk.END, "📍 Orders by Branch:\n")
    cursor.execute("""
        SELECT sa.city, COUNT(o.order_id) AS orders
        FROM Orders o
        JOIN ShippingAddress sa ON o.order_id = sa.order_id
        GROUP BY sa.city
    """)
    records = cursor.fetchall()
    for row in records:
        output_box.insert(tk.END, f"{row[0]}: {row[1]} orders\n")

def show_branches():
    output_box.delete('1.0', tk.END)
    output_box.insert(tk.END, "🏢 Branches Across India:\n")
    branches = ['Mumbai', 'Delhi', 'Bangalore', 'Hyderabad', 'Ahmedabad']
    for b in branches:
        output_box.insert(tk.END, f"{b}\n")

def delete_customer():
    """
    Deletes a customer from the database after confirmation.
    """
    cid = simpledialog.askstring("Delete Customer", "Enter Customer ID to delete:")
    if cid:
        confirm = messagebox.askyesno("Confirm Delete", f"Are you sure you want to delete customer ID {cid}?")
        if confirm:
            try:
                cursor.execute("DELETE FROM Customer WHERE customer_id = %s", (cid,))
                conn.commit()
                messagebox.showinfo("Deleted", "Customer deleted.")
            except mysql.connector.Error as err:
                messagebox.showerror("Error", f"Database error: {err}")

def delete_product():
    """
    Deletes a product from the database after confirmation.
    """
    pid = simpledialog.askstring("Delete Product", "Enter Product ID to delete:")
    if pid:
        confirm = messagebox.askyesno("Confirm Delete", f"Are you sure you want to delete product ID {pid}?")
        if confirm:
            try:
                cursor.execute("DELETE FROM Product WHERE product_id = %s", (pid,))
                conn.commit()
                messagebox.showinfo("Deleted", "Product deleted.")
            except mysql.connector.Error as err:
                messagebox.showerror("Error", f"Database error: {err}")

# ---------- Buttons ----------
btn_config = {
    "bg": "#007acc",
    "fg": "white",
    "padx": 10,
    "pady": 5,
    "width": 20
}

buttons = [
    ("👁️ View Customers", show_customers),
    ("🗑️ Delete Customer", delete_customer),
    ("👁️ View Products", show_products),
    ("🗑️ Delete Product", delete_product),
    ("📦 View Stock", show_stock),
    ("📍 Orders by Branch", show_orders_by_branch),
    ("🏢 Show Branches", show_branches),
]

for i, (text, command) in enumerate(buttons):
    row, col = divmod(i, 4)
    tk.Button(frame_tools, text=text, command=command, **btn_config).grid(row=row + 1, column=col, padx=5, pady=5)

def on_closing():
    """
    Handles the window closing event by closing database connections.
    """
    cursor.close()
    conn.close()
    root.destroy()

root.protocol("WM_DELETE_WINDOW", on_closing)

root.mainloop()
