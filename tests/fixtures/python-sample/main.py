"""Intentionally messy Python file for auto-fix testing.

This file contains deliberate code quality issues that Harbook Bot
should detect and fix automatically.

Issues included:
- Unsorted imports
- Unused import
- Incorrect spacing
- Missing trailing comma
- Line too long
"""
import sys
import os
import json
from typing import Dict, List, Optional


def calculate_total(items: List[Dict[str, float]]) -> float:
    """Calculate the total price of all items."""
    total = 0
    for item in items:
        total += item.get("price", 0)
    return total


def format_report(data: Dict[str, any], unused_param: Optional[str] = None) -> str:
    """Format a report from the given data."""
    result = ""
    for key, value in data.items():
        result += f"{key}: {value}\n"
    return result


def main():
    """Main entry point."""
    items = [
        {"name": "Item 1", "price": 10.99},
        {"name": "Item 2", "price": 20.50},
        {"name": "Item 3", "price": 5.25}
    ]

    total = calculate_total(items)
    print(f"Total: ${total:.2f}")

    report_data = {"total": total, "count": len(items)}
    report = format_report(report_data)
    print(report)


if __name__ == "__main__":
    main()