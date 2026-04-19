from __future__ import annotations

import csv
import random
from datetime import date, timedelta
from pathlib import Path


BASE_DIR = Path(__file__).resolve().parents[1]
DATA_DIR = BASE_DIR / "data"
RANDOM_SEED = 42

CUSTOMER_LOCATIONS = [
    ("Mumbai", "Maharashtra", "West"),
    ("Pune", "Maharashtra", "West"),
    ("Delhi", "Delhi", "North"),
    ("Jaipur", "Rajasthan", "North"),
    ("Bengaluru", "Karnataka", "South"),
    ("Chennai", "Tamil Nadu", "South"),
    ("Hyderabad", "Telangana", "South"),
    ("Kolkata", "West Bengal", "East"),
    ("Bhubaneswar", "Odisha", "East"),
    ("Patna", "Bihar", "East"),
]

PRODUCTS = [
    (1, "Laptop Pro 14", "Technology", "Laptops", 820.0),
    (2, "Wireless Mouse", "Technology", "Accessories", 22.0),
    (3, "Laser Printer", "Technology", "Printers", 210.0),
    (4, "Monitor 24", "Technology", "Monitors", 185.0),
    (5, "Ergo Chair", "Furniture", "Chairs", 145.0),
    (6, "Executive Desk", "Furniture", "Desks", 295.0),
    (7, "Bookshelf", "Furniture", "Storage", 110.0),
    (8, "Notebook Pack", "Office Supplies", "Paper", 12.0),
    (9, "Pen Set", "Office Supplies", "Writing", 8.0),
    (10, "Storage Box", "Office Supplies", "Storage", 15.0),
    (11, "Desk Organizer", "Office Supplies", "Accessories", 18.0),
    (12, "Conference Headset", "Technology", "Accessories", 54.0),
]


def write_csv(path: Path, rows: list[dict], fieldnames: list[str]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8") as file:
        writer = csv.DictWriter(file, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)


def build_customers(count: int = 400) -> list[dict]:
    segments = ["Consumer", "Corporate", "Home Office"]
    segment_weights = [0.55, 0.3, 0.15]
    start_join_date = date(2022, 1, 1)
    end_join_date = date(2025, 6, 30)
    days_range = (end_join_date - start_join_date).days

    customers = []
    for customer_id in range(1, count + 1):
        city, state, region = random.choice(CUSTOMER_LOCATIONS)
        customers.append(
            {
                "customer_id": customer_id,
                "customer_name": f"Customer {customer_id}",
                "segment": random.choices(segments, weights=segment_weights, k=1)[0],
                "city": city,
                "state": state,
                "region": region,
                "join_date": (start_join_date + timedelta(days=random.randint(0, days_range))).isoformat(),
            }
        )
    return customers


def build_products() -> list[dict]:
    return [
        {
            "product_id": product_id,
            "product_name": product_name,
            "category": category,
            "subcategory": subcategory,
            "base_price": base_price,
        }
        for product_id, product_name, category, subcategory, base_price in PRODUCTS
    ]


def choose_discount(category: str, channel: str) -> float:
    if category == "Furniture":
        return random.choices([0.0, 0.05, 0.1, 0.15, 0.2], weights=[10, 18, 26, 28, 18], k=1)[0]
    if channel == "Online":
        return random.choices([0.0, 0.05, 0.1, 0.15], weights=[20, 35, 30, 15], k=1)[0]
    return random.choices([0.0, 0.05, 0.1, 0.15], weights=[30, 35, 25, 10], k=1)[0]


def estimate_cost_ratio(category: str, discount: float) -> float:
    base_ratio = {
        "Technology": random.uniform(0.62, 0.78),
        "Furniture": random.uniform(0.58, 0.74),
        "Office Supplies": random.uniform(0.48, 0.68),
    }[category]
    discount_penalty = discount * 0.22
    return min(base_ratio + discount_penalty, 0.9)


def return_probability(category: str, discount: float, ship_days: int) -> float:
    probability = 0.03
    if category == "Furniture":
        probability += 0.04
    if discount >= 0.15:
        probability += 0.03
    if ship_days >= 5:
        probability += 0.02
    return min(probability, 0.16)


def build_orders(customers: list[dict], products: list[dict], count: int = 8000) -> list[dict]:
    start_date = date(2024, 1, 1)
    end_date = date(2025, 12, 31)
    total_days = (end_date - start_date).days

    channel_weights = {"Online": 0.62, "Offline": 0.38}
    payment_modes = ["Card", "UPI", "Net Banking", "Cash on Delivery"]
    payment_weights = [0.34, 0.38, 0.16, 0.12]

    orders = []
    for order_id in range(1, count + 1):
        customer = random.choice(customers)
        product = random.choice(products)
        order_date = start_date + timedelta(days=random.randint(0, total_days))
        ship_days = random.randint(1, 6)
        ship_date = order_date + timedelta(days=ship_days)
        channel = random.choices(list(channel_weights.keys()), weights=list(channel_weights.values()), k=1)[0]
        quantity = random.randint(1, 5 if product["category"] == "Technology" else 8)
        unit_price = round(product["base_price"] * random.uniform(0.94, 1.08), 2)
        discount_pct = choose_discount(product["category"], channel)
        gross_sales_amount = round(quantity * unit_price, 2)
        sales_amount = round(gross_sales_amount * (1 - discount_pct), 2)
        cost_ratio = estimate_cost_ratio(product["category"], discount_pct)
        cost_amount = round(gross_sales_amount * cost_ratio, 2)
        profit_amount = round(sales_amount - cost_amount, 2)
        returned_flag = "Yes" if random.random() < return_probability(product["category"], discount_pct, ship_days) else "No"

        orders.append(
            {
                "order_id": order_id,
                "order_date": order_date.isoformat(),
                "ship_date": ship_date.isoformat(),
                "order_year": order_date.year,
                "order_month": order_date.month,
                "order_quarter": f"Q{((order_date.month - 1) // 3) + 1}",
                "customer_id": customer["customer_id"],
                "product_id": product["product_id"],
                "region": customer["region"],
                "sales_channel": channel,
                "payment_mode": random.choices(payment_modes, weights=payment_weights, k=1)[0],
                "quantity": quantity,
                "unit_price": unit_price,
                "discount_pct": discount_pct,
                "gross_sales_amount": gross_sales_amount,
                "sales_amount": sales_amount,
                "cost_amount": cost_amount,
                "profit_amount": profit_amount,
                "ship_days": ship_days,
                "returned_flag": returned_flag,
            }
        )
    return orders


def main() -> None:
    random.seed(RANDOM_SEED)
    customers = build_customers()
    products = build_products()
    orders = build_orders(customers, products)

    write_csv(
        DATA_DIR / "customers.csv",
        customers,
        ["customer_id", "customer_name", "segment", "city", "state", "region", "join_date"],
    )
    write_csv(
        DATA_DIR / "products.csv",
        products,
        ["product_id", "product_name", "category", "subcategory", "base_price"],
    )
    write_csv(
        DATA_DIR / "orders.csv",
        orders,
        [
            "order_id",
            "order_date",
            "ship_date",
            "order_year",
            "order_month",
            "order_quarter",
            "customer_id",
            "product_id",
            "region",
            "sales_channel",
            "payment_mode",
            "quantity",
            "unit_price",
            "discount_pct",
            "gross_sales_amount",
            "sales_amount",
            "cost_amount",
            "profit_amount",
            "ship_days",
            "returned_flag",
        ],
    )
    print(f"Retail data generated in: {DATA_DIR}")


if __name__ == "__main__":
    main()
