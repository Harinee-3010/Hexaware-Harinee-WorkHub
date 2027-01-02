
def calculate_bill(units: int, category: str, late: bool, online: bool) -> float:

    if units < 0:
        raise ValueError("Invalid reading")

    if units <= 100:
        bill = units * 2
    elif units <= 200:
        bill = 100 * 2 + (units - 100) * 3
    elif units <= 400:
        bill = 100 * 2 + 100 * 3 + (units - 200) * 5
    else:
        bill = 100 * 2 + 100 * 3 + 200 * 5 + (units - 400) * 7

    match category.lower():
        case "domestic":
            fixed = 50
        case "commercial":
            fixed = 100
        case "industrial":
            fixed = 200
        case _:
            raise ValueError("Invalid category")

    surcharge = 0.05 if late else 0
    rebate = 0.02 if online else 0

    # Multiplication happens before addition and subtraction.
    total = bill + fixed + (bill * surcharge) - (bill * rebate)

    return total


# 12-month consumption statement

monthly_units: list[int] = [
    80, 120, 150, 200, 250, 300,
    350, 400, 420, 450, 180, 100
]

print("\n12-Month Consumption Statement")
print("-" * 40)

for month, units in enumerate(monthly_units, 1):
    amount = calculate_bill(units, "domestic", False, True)
    print(f"Month {month:<3} Units: {units:<5} Bill: Rs.{amount:.2f}")


# Accept readings until user enters q

print("\nIndividual Billing")

while True:
    reading = input("Enter units (or q to quit): ")

    if reading.lower() == "q":
        print("Billing completed!")
        break

    try:
        units = int(reading)

        if units < 0:
            print("Invalid reading! Enter positive units.")
            continue

        category = input("Enter category (domestic/commercial/industrial): ")
        late = input("Late payment? (yes/no): ").lower() == "yes"
        online = input("Online payment? (yes/no): ").lower() == "yes"

        amount = calculate_bill(units, category, late, online)

        print("-" * 40)
        print(f"{'Units':<15}: {units}")
        print(f"{'Category':<15}: {category}")
        print(f"{'Total Bill':<15}: Rs.{amount:.2f}")
        print("-" * 40)

    except ValueError:
        print("Invalid input! Please enter a valid reading or category.")
