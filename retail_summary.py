"""Retail sales summary using synthetic data or a CSV file.
Columns: date (YYYY-MM-DD), product, quantity, unit_price.
Positive quantities and prices only; returns are excluded.
Run: python retail_summary.py [sales.csv]
"""

import csv
import io
import sys
from collections import defaultdict
from datetime import date
from decimal import Decimal, InvalidOperation

SAMPLE = """date,product,quantity,unit_price
2024-01-05,Mug,2,10
2024-01-12,Bag,1,20
2024-02-05,Mug,3,10
2024-02-12,Bag,2,20
2024-03-05,Mug,4,10
2024-03-12,Bag,1,20
2024-03-14,Mug,-1,10
"""

def summarize(stream):
    monthly = defaultdict(Decimal)
    products = defaultdict(Decimal)
    skipped = 0
    for row in csv.DictReader(stream):
        try:
            day = date.fromisoformat(row["date"])
            product = row["product"].strip()
            qty = int(row["quantity"])
            price = Decimal(row["unit_price"])
            if not product or qty <= 0 or not price.is_finite() or price <= 0:
                raise ValueError("invalid row")
        except (KeyError, TypeError, ValueError, InvalidOperation, AttributeError):
            skipped += 1
            continue
        revenue = qty * price
        monthly[day.strftime("%Y-%m")] += revenue
        products[product] += revenue
    return monthly, products, skipped

def main():
    if len(sys.argv) > 2:
        raise SystemExit("Usage: python retail_summary.py [sales.csv]")
    if len(sys.argv) == 2:
        with open(sys.argv[1], encoding="utf-8-sig", newline="") as handle:
            monthly, products, skipped = summarize(handle)
    else:
        monthly, products, skipped = summarize(io.StringIO(SAMPLE))
    print("Monthly revenue")
    for month, amount in sorted(monthly.items()):
        print(f"{month}: {amount:.2f}")
    print("Product revenue")
    for product, amount in sorted(products.items(), key=lambda item: (-item[1], item[0])):
        print(f"{product}: {amount:.2f}")
    print(f"Rows skipped: {skipped}")

if __name__ == "__main__":
    main()
