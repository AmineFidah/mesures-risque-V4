"""
V4 Caisse Amane - backtest 2019
Data alignment only: MASI, CAC 40, EUR/MAD (Investing.com exports, 2014-2019).
Method: inner join on the dates where all three series are quoted.
"""

import numpy as np
import pandas as pd

FILES = {
    "MASI":   "Moroccan All Shares Historical Data.csv",
    "CAC":    "CAC 40 Historical Data.csv",
    "EURMAD": "EUR_MAD Historical Data.csv",
}
START, END = "2014-01-01", "2019-12-31"


def load_investing(path, name):
    """Read an Investing.com CSV and return the closing price as a dated Series."""
    df = pd.read_csv(path, encoding="utf-8-sig", thousands=",", usecols=["Date", "Price"])
    df["Date"] = pd.to_datetime(df["Date"], format="%m/%d/%Y")
    s = df.set_index("Date")["Price"].astype(float).sort_index().loc[START:END]
    s = s[~s.index.duplicated(keep="last")]
    s.name = name
    return s


# 1. Load the three series
series = {name: load_investing(path, name) for name, path in FILES.items()}

# 2. Inner join: keep only dates on which all three are quoted
prices = pd.concat(series.values(), axis=1, join="inner").dropna()

# 3. CAC 40 converted into dirhams
prices["CAC_MAD"] = prices["CAC"] * prices["EURMAD"]

# 4. Log returns between consecutive retained dates
daily = np.log(prices).diff().dropna()
weekly = np.log(prices.resample("W-FRI").last()).diff().dropna()

# 5. Checks
assert prices.index.is_monotonic_increasing
assert np.allclose(daily["CAC_MAD"], daily["CAC"] + daily["EURMAD"])
for name, s in series.items():
    print(f"{name:7s} {len(s):5d} rows, {len(s.index.difference(prices.index)):3d} dropped")
print(f"Aligned: {len(prices)} dates, {prices.index[0].date()} -> {prices.index[-1].date()}")

# 6. Save
prices.to_csv("prices_aligned.csv")
daily.to_csv("returns_daily.csv")
weekly.to_csv("returns_weekly.csv")
