def check_eligibility(a: dict) -> str:

    age: int = a["age"]
    income: float = a["income"]
    emi: float = a["emi"]
    score: int = a["score"]
    employment: str = a["employment"]
    loans: int = a["loans"]

    if age < 0:
        return "Invalid Age"
    elif age < 21 or age > 60:
        return "Not Eligible - Age"
    elif income <= 0:
        return "Invalid Income"
    elif score < 300 or score > 900:
        return "Invalid Score"
    elif income < 3 * emi:
        return "Not Eligible - Income"
    elif loans > 2:
        return "Not Eligible - Loans"
    elif employment not in ["Salaried", "Self-employed"]:
        return "Not Eligible - Employment"
    else:
        if score >= 750:
            band = "High"
        elif score >= 650:
            band = "Medium"
        else:
            band = "Low"

        match band:
            case "High":
                rate, product = 8.5, "Premium Loan"
            case "Medium":
                rate, product = 10.0, "Standard Loan"
            case "Low":
                rate, product = 12.0, "Basic Loan"

        return f"Approved - {product} - {rate}%"


applicants: list[dict] = [
    {"name": "Arun", "age": 25, "income": 50000, "emi": 10000, "score": 780, "employment": "Salaried", "loans": 1},
    {"name": "Priya", "age": 30, "income": 40000, "emi": 15000, "score": 700, "employment": "Salaried", "loans": 0},
    {"name": "Kumar", "age": 45, "income": 60000, "emi": 10000, "score": 620, "employment": "Self-employed", "loans": 1},
    {"name": "Divya", "age": 19, "income": 30000, "emi": 5000, "score": 750, "employment": "Salaried", "loans": 0},
    {"name": "Ravi", "age": -5, "income": 40000, "emi": 5000, "score": 700, "employment": "Salaried", "loans": 0},
    {"name": "Meena", "age": 35, "income": 0, "emi": 5000, "score": 720, "employment": "Salaried", "loans": 0},
    {"name": "John", "age": 40, "income": 70000, "emi": 10000, "score": 950, "employment": "Salaried", "loans": 1},
    {"name": "Ram", "age": 28, "income": 45000, "emi": 10000, "score": 800, "employment": "Salaried", "loans": 3},
    {"name": "Sara", "age": 32, "income": 55000, "emi": 10000, "score": 760, "employment": "Salaried", "loans": 0},
    {"name": "Ajay", "age": 50, "income": 50000, "emi": 10000, "score": 680, "employment": "Self-employed", "loans": 1}
]

approvals: int = 0

print(f"{'Applicant':<12} {'Decision'}")
print("-" * 65)

for a in applicants:

    if a["age"] < 0:
        print(f"{a['name']:<12} Invalid Record")
        continue

    result: str = check_eligibility(a)
    print(f"{a['name']:<12} {result}")

    if result.startswith("Approved"):
        approvals += 1

    if approvals == 3:
        print("Daily approval limit reached!")
        break

else:
    print("All applicants processed successfully.")
