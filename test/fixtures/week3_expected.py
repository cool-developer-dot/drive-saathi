"""Works out the expected Week 3 numbers from week3_numbers.csv.

This is the independent check for the app's numbers module: it is written
from the rules below, in another language, and never runs the app's code.
Its output, week3_numbers_expected.csv, is what the unit test compares the
app against. It also writes week3_numbers.xlsx, a spreadsheet copy with
formulas you can open and check by hand.

Run it after changing the fixture:
    python3 test/fixtures/week3_expected.py

Rules
 1. Deleted rows count nowhere.
 2. A row belongs to the calendar month of its time in Asia/Karachi
    (times are stored in UTC).
 3. Totals add up the amounts of fuel, expense and service rows in PKR,
    exactly, in paisa. Rows in another currency are left out and counted.
 4. Fuel is fuel rows; other is everything else.
 5. Groups: maintenance = service rows and repair or service expenses;
    taxes = token tax and registration; tolls and parking; fines = challan;
    insurance; other.
 6. Distance: per vehicle, every odometer value in time order (the starting
    value and every log that has one). A meter-reset reading starts a new
    count. A value higher than the highest so far in its count adds the
    difference to its own month. A starting value of 0 means never read.
 7. Mileage: per vehicle, fill-ups in time order. Between one full tank and
    the next, distance is the odometer difference and fuel is every fill-up
    after the first, up to and including the closing full tank. A fill-up
    marked "missed previous", or a meter reset in between, breaks the chain.
    The interval belongs to the month of the closing full tank.
 8. Cost per km = total in paisa / km driven, in the same period.
"""

import csv
import os
from datetime import datetime, timezone
from decimal import Decimal
from fractions import Fraction
from zoneinfo import ZoneInfo

HERE = os.path.dirname(os.path.abspath(__file__))
ZONE = ZoneInfo("Asia/Karachi")
CURRENCY = "PKR"
MONTHS = ["2026-07", "2026-08", "2026-09", "2026-10", "2026-11", "2026-12"]
GROUPS = {
    "parking": "tollsParking",
    "toll": "tollsParking",
    "tokenTax": "taxes",
    "registration": "taxes",
    "challan": "fines",
    "insurance": "insurance",
    "repair": "maintenance",
    "service": "maintenance",
    "other": "other",
}


def parse_time(text):
    return datetime.strptime(text, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc)


def month_of(when):
    local = when.astimezone(ZONE)
    return f"{local.year}-{local.month:02d}"


def paisa(text):
    return int(Decimal(text) * 100)


def litres_milli(text):
    return int(Decimal(text) * 1000)


def load():
    with open(os.path.join(HERE, "week3_numbers.csv"), newline="") as f:
        rows = [r for r in csv.DictReader(f) if r["deleted"] != "yes"]
    for r in rows:
        r["when"] = parse_time(r["at_utc"])
        r["month"] = month_of(r["when"])
    return rows


def costs(rows):
    return [r for r in rows if r["type"] in ("fuel", "expense", "service") and r["amount"]]


def totals(rows, vehicle, months):
    fuel = other = left_out = 0
    groups = {}
    for r in costs(rows):
        if vehicle != "ALL" and r["vehicle"] != vehicle:
            continue
        if months is not None and r["month"] not in months:
            continue
        if r["currency"] != CURRENCY:
            left_out += 1
            continue
        amount = paisa(r["amount"])
        if r["type"] == "fuel":
            fuel += amount
            group = "fuel"
        elif r["type"] == "service":
            other += amount
            group = "maintenance"
        else:
            other += amount
            group = GROUPS[r["category"]]
        groups[group] = groups.get(group, 0) + amount
    return fuel, other, left_out, groups


def distance_by_month(rows, vehicle):
    points = [r for r in rows if r["vehicle"] == vehicle and r["odometer_km"]]
    points.sort(key=lambda r: (r["when"], int(r["odometer_km"])))
    result = {}
    highest = None
    for r in points:
        metres = int(r["odometer_km"]) * 1000
        if metres == 0 and r["meter_reset"] != "yes":
            continue
        if r["meter_reset"] == "yes" or highest is None:
            highest = metres
            continue
        if metres > highest:
            result[r["month"]] = result.get(r["month"], 0) + metres - highest
            highest = metres
    return result


def intervals(rows, vehicle):
    fills = sorted(
        (r for r in rows if r["vehicle"] == vehicle and r["type"] == "fuel"),
        key=lambda r: (r["when"], int(r["odometer_km"])),
    )
    resets = sorted(
        r["when"] for r in rows
        if r["vehicle"] == vehicle and r["meter_reset"] == "yes"
    )
    result = []
    anchor = None
    fuel_since = 0
    for fill in fills:
        crossed = anchor is not None and any(anchor["when"] < t <= fill["when"] for t in resets)
        if crossed or fill["missed_previous"] == "yes":
            anchor = None
            fuel_since = 0
        if anchor is not None:
            fuel_since += litres_milli(fill["quantity"])
        if fill["full_tank"] == "yes":
            if anchor is not None:
                distance = (int(fill["odometer_km"]) - int(anchor["odometer_km"])) * 1000
                if distance > 0 and fuel_since > 0:
                    result.append((fill["id"], fill["month"], distance, fuel_since))
            anchor = fill
            fuel_since = 0
    return result


def main():
    rows = load()
    out = []

    def add(metric, vehicle, period, value):
        out.append({"metric": metric, "vehicle": vehicle, "period": period, "value": value})

    periods = [(m, {m}) for m in MONTHS] + [("2026", set(MONTHS)), ("all", None)]
    for vehicle in ("V1", "V2", "ALL"):
        vehicles = ["V1", "V2"] if vehicle == "ALL" else [vehicle]
        monthly = {}
        for v in vehicles:
            for m, d in distance_by_month(rows, v).items():
                monthly[m] = monthly.get(m, 0) + d
        ivs = [iv for v in vehicles for iv in intervals(rows, v)]

        for name, months in periods:
            fuel, other, left_out, groups = totals(rows, vehicle, months)
            add("total_minor", vehicle, name, fuel + other)
            add("fuel_minor", vehicle, name, fuel)
            add("other_minor", vehicle, name, other)
            add("excluded", vehicle, name, left_out)
            dist = sum(d for m, d in monthly.items() if months is None or m in months)
            add("distance_m", vehicle, name, dist)
            if dist > 0:
                ratio = Fraction(fuel + other) / Fraction(dist, 1000)
                add("cost_per_km_minor", vehicle, name, f"{ratio.numerator}/{ratio.denominator}")
            else:
                add("cost_per_km_minor", vehicle, name, "none")
            chosen = [iv for iv in ivs if months is None or iv[1] in months]
            add("eff_distance_m", vehicle, name, sum(iv[2] for iv in chosen))
            add("eff_quantity_milli", vehicle, name, sum(iv[3] for iv in chosen))
            if name == "all":
                for group in ["fuel", "maintenance", "insurance", "taxes", "tollsParking", "fines", "other"]:
                    add(f"group_{group}_minor", vehicle, name, groups.get(group, 0))
        if vehicle != "ALL":
            for end_id, month, dist, qty in intervals(rows, vehicle):
                add("interval", vehicle, end_id, f"{dist}/{qty}")

    path = os.path.join(HERE, "week3_numbers_expected.csv")
    with open(path, "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=["metric", "vehicle", "period", "value"])
        writer.writeheader()
        writer.writerows(out)
    print(f"wrote {len(out)} expected values to {path}")
    write_spreadsheet(rows, out)


def write_spreadsheet(rows, expected):
    try:
        from openpyxl import Workbook
        from openpyxl.styles import Font
    except ImportError:
        print("openpyxl not installed: spreadsheet copy skipped")
        return
    wb = Workbook()
    logs = wb.active
    logs.title = "Logs"
    with open(os.path.join(HERE, "week3_numbers.csv"), newline="") as f:
        raw = list(csv.reader(f))
    header = raw[0] + ["month (Karachi)", "amount in paisa", "counted (PKR, not deleted)"]
    logs.append(header)
    for i, r in enumerate(raw[1:], start=2):
        when = parse_time(r[3])
        values = list(r)
        for col in (4, 6, 11):  # odometer, quantity, amount as numbers
            if values[col]:
                values[col] = float(Decimal(values[col]))
        logs.append(values + [month_of(when)])
        # Formulas, so the totals can be checked in the spreadsheet itself.
        logs[f"R{i}"] = f'=IF(L{i}="",0,ROUND(L{i}*100,0))'
        logs[f"S{i}"] = f'=IF(AND(M{i}="PKR",N{i}<>"yes"),1,0)'
    for cell in logs[1]:
        cell.font = Font(bold=True)
    last = len(raw)

    sheet = wb.create_sheet("Monthly totals")
    sheet.append(["Vehicle", "Month", "Fuel (paisa)", "Other (paisa)", "Total (paisa)", "Other currency, left out"])
    for cell in sheet[1]:
        cell.font = Font(bold=True)
    r = 2
    for vehicle in ("V1", "V2"):
        for month in MONTHS[3:]:
            rng = f"Logs!$B$2:$B${last}"
            mon = f"Logs!$Q$2:$Q${last}"
            typ = f"Logs!$C$2:$C${last}"
            amt = f"Logs!$R$2:$R${last}"
            ok = f"Logs!$S$2:$S${last}"
            cur = f"Logs!$M$2:$M${last}"
            dele = f"Logs!$N$2:$N${last}"
            sheet.append([
                vehicle,
                month,
                f'=SUMIFS({amt},{rng},A{r},{mon},B{r},{typ},"fuel",{ok},1)',
                f'=SUMIFS({amt},{rng},A{r},{mon},B{r},{typ},"<>fuel",{ok},1)',
                f"=C{r}+D{r}",
                f'=COUNTIFS({rng},A{r},{mon},B{r},{cur},"<>PKR",{cur},"<>",{dele},"<>yes")',
            ])
            r += 1

    exp = wb.create_sheet("Expected (script)")
    exp.append(["metric", "vehicle", "period", "value"])
    for cell in exp[1]:
        cell.font = Font(bold=True)
    for row in expected:
        exp.append([row["metric"], row["vehicle"], row["period"], row["value"]])

    rules = wb.create_sheet("Rules")
    for line in __doc__.strip().splitlines():
        rules.append([line])

    path = os.path.join(HERE, "week3_numbers.xlsx")
    wb.save(path)
    print(f"wrote {path}")


if __name__ == "__main__":
    main()
