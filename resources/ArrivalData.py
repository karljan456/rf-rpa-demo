"""Tiny Python keyword library: reads the arrivals CSV for the bot and the tests."""
import csv


def read_arrivals(path):
    """Returns every row of the CSV file as a dictionary (column name -> value)."""
    with open(path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))
