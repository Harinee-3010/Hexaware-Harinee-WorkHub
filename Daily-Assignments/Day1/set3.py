import csv
import os
import random
import time
from datetime import datetime, timedelta

# Create sample CSV if it does not exist
if not os.path.exists("patients.csv"):
    with open("patients.csv", "w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["patientId", "patientName", "urgency",
                         "arrivalTime", "startTime", "endTime"])

        for i in range(20000):
            start = datetime(2026, 12, 20, 9, 0) + timedelta(minutes=i % 480)
            end = start + timedelta(minutes=random.choice([30, 45, 60]))
            arrival = start - timedelta(minutes=10)

            writer.writerow([
                1001 + i, "Patient" + str(i),
                random.randint(1, 5),
                arrival.strftime("%H:%M"),
                start.strftime("%H:%M"),
                end.strftime("%H:%M")
            ])

# Load records
with open("patients.csv") as f:
    patients = list(csv.DictReader(f))

for p in patients:
    p["patientId"] = int(p["patientId"])
    p["urgency"] = int(p["urgency"])

print("Total patients:", len(patients))

# TASK 1: LINEAR AND BINARY SEARCH

def linear_search(data, target):
    for i, p in enumerate(data):
        if p["patientId"] == target:
            return i
    return -1

def binary_search(data, target):
    low, high = 0, len(data) - 1

    while low <= high:
        mid = (low + high) // 2

        if data[mid]["patientId"] == target:
            return mid
        elif data[mid]["patientId"] < target:
            low = mid + 1
        else:
            high = mid - 1

    return -1

sorted_patients = sorted(patients, key=lambda p: p["patientId"])
targets = random.sample(
    [p["patientId"] for p in sorted_patients], 1000
)

start = time.time()
for target in targets:
    linear_search(patients, target)
print("Linear search time:", time.time() - start)

start = time.time()
for target in targets:
    binary_search(sorted_patients, target)
print("Binary search time:", time.time() - start)

# TASK 2: SELECTION SORT AND QUICK SORT

def selection_sort(data):
    data = data.copy()
    swaps = 0

    for i in range(len(data)):
        best = i

        for j in range(i + 1, len(data)):
            if (data[j]["urgency"], data[j]["arrivalTime"]) < \
               (data[best]["urgency"], data[best]["arrivalTime"]):
                best = j

        if best != i:
            data[i], data[best] = data[best], data[i]
            swaps += 1

    return data, swaps

def quick_sort(data):
    data = data.copy()
    swaps = [0]

    def partition(low, high):
        pivot = (data[high]["urgency"], data[high]["arrivalTime"])
        i = low - 1

        for j in range(low, high):
            key = (data[j]["urgency"], data[j]["arrivalTime"])

            if key <= pivot:
                i += 1
                data[i], data[j] = data[j], data[i]
                swaps[0] += 1

        data[i + 1], data[high] = data[high], data[i + 1]
        swaps[0] += 1
        return i + 1

    def sort(low, high):
        if low < high:
            pi = partition(low, high)
            sort(low, pi - 1)
            sort(pi + 1, high)

    sort(0, len(data) - 1)
    return data, swaps[0]

sample = patients[:1000]

start = time.time()
selection_result, selection_swaps = selection_sort(sample)
print("Selection sort time:", time.time() - start)
print("Selection sort swaps:", selection_swaps)

start = time.time()
quick_result, quick_swaps = quick_sort(sample)
print("Quick sort time:", time.time() - start)
print("Quick sort swaps:", quick_swaps)

print("First 5 sorted appointments:")
for p in quick_result[:5]:
    print(p["patientId"], p["urgency"], p["arrivalTime"])

# TASK 3: DETECT DOUBLE-BOOKED SLOTS

seen = set()
duplicates = []

for p in patients:
    key = (p["patientId"], p["startTime"], p["endTime"])

    if key in seen:
        duplicates.append(key)
    else:
        seen.add(key)

print("Double-booked slots:", len(duplicates))

# TASK 4: CUSTOM STACK AND QUEUE

class Stack:
    def __init__(self):
        self.items = []

    def push(self, item):
        self.items.append(item)

    def pop(self):
        if self.items:
            return self.items.pop()
        return None

class Queue:
    def __init__(self):
        self.items = []
        self.front = 0

    def enqueue(self, item):
        self.items.append(item)

    def dequeue(self):
        if self.front < len(self.items):
            item = self.items[self.front]
            self.front += 1
            return item
        return None

stack = Stack()
stack.push("Patient 1001")
stack.push("Patient 1002")
print("Recent patient:", stack.pop())

queue = Queue()
queue.enqueue("Patient 1001")
queue.enqueue("Patient 1002")
print("Next walk-in:", queue.dequeue())

# TASK 5: DP AND GREEDY APPOINTMENT SCHEDULING

appointments = [
    (1, 3), (2, 5), (4, 6),
    (6, 8), (5, 9), (8, 10)
]

# Greedy: choose earliest finishing appointment
def greedy_schedule(data):
    data = sorted(data, key=lambda x: x[1])
    selected = []
    last_end = -1

    for start, end in data:
        if start >= last_end:
            selected.append((start, end))
            last_end = end

    return selected

# DP: maximum number of non-overlapping appointments
def dp_schedule(data):
    data = sorted(data, key=lambda x: x[1])
    n = len(data)
    dp = [0] * (n + 1)

    for i in range(1, n + 1):
        start, end = data[i - 1]
        previous = 0

        for j in range(i - 1, 0, -1):
            if data[j - 1][1] <= start:
                previous = j
                break

        dp[i] = max(dp[i - 1], 1 + dp[previous])

    return dp[n]

greedy_result = greedy_schedule(appointments)
dp_result = dp_schedule(appointments)

print("Greedy appointments:", greedy_result)
print("Greedy maximum:", len(greedy_result))
print("DP maximum:", dp_result)
