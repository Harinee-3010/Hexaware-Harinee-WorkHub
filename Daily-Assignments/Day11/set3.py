
def calculate_premium(a: dict) -> float:

    age: int = a["age"]
    weight: float = a["weight"]
    height: float = a["height"]
    smoker: bool = a["smoker"]
    term: int = a["term"]

    bmi: float = weight / (height * height)

    if bmi < 18.5:
        category = "Underweight"
        loading = 0.05
    elif bmi < 25:
        category = "Normal"
        loading = 0
    elif bmi < 30:
        category = "Overweight"
        loading = 0.10
    else:
        category = "Obese"
        loading = 0.20

    match age:
        case x if x < 18 or x > 60:
            return None
        case x if x <= 30:
            base = 5000
        case x if x <= 45:
            base = 7000
        case x if x <= 60:
            base = 10000

    if term == 10:
        base += 1000
    elif term == 20:
        base += 2000
    else:
        return None

    # Loading and smoker charges are applied to base premium.
    premium = base * (1 + loading + (0.15 if smoker else 0))

    print(f"BMI: {bmi:.2f} | Category: {category}")
    return premium


applicants: list[dict] = [
    {"name": "Arun", "age": 25, "weight": 65, "height": 1.70, "smoker": False, "term": 10},
    {"name": "Priya", "age": 35, "weight": 70, "height": 1.65, "smoker": True, "term": 20},
    {"name": "Kumar", "age": 50, "weight": 85, "height": 1.75, "smoker": False, "term": 10},
    {"name": "Divya", "age": 28, "weight": 45, "height": 1.60, "smoker": False, "term": 20},
    {"name": "Ravi", "age": 65, "weight": 80, "height": 1.70, "smoker": True, "term": 10},
    {"name": "Meena", "age": 40, "weight": 90, "height": 1.60, "smoker": False, "term": 20},
    {"name": "John", "age": 30, "weight": 75, "height": 1.80, "smoker": True, "term": 10},
    {"name": "Sara", "age": 45, "weight": 60, "height": 1.65, "smoker": False, "term": 20}
]

print("\nINSURANCE PREMIUM REPORT")
print("-" * 55)

valid: bool = True

for a in applicants:

    if a["age"] < 18 or a["age"] > 60 or a["height"] <= 0 or a["weight"] <= 0:
        print(f"{a['name']:<12} Not Eligible")
        valid = False
        break

    premium = calculate_premium(a)

    if premium is None:
        print(f"{a['name']:<12} Invalid Policy")
        valid = False
        break

    print(f"{a['name']:<12} Premium: Rs.{premium:.2f}")

else:
    print("All applicants are valid.")


# Type conversion error handling

print("\nINPUT VALIDATION")

try:
    age = int(input("Enter age: "))
    print(f"Age entered: {age}")

except ValueError:
    print("Invalid input! Enter a valid integer.")

try:
    value = input("Enter another value: ")

    if value == "":
        raise ValueError("Empty input")

    number = int(value)
    print(f"Converted number: {number}")

except ValueError as e:
    print(f"Input error: {e}")
