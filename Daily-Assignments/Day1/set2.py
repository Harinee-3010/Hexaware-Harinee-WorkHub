import csv
import time
from datetime import datetime
from collections import deque

with open("transactions.csv", "r") as f:
    transactions = list(csv.DictReader(f))

for t in transactions:
    t["transactionId"] = int(t["transactionId"])
    t["amount"] = float(t["amount"])

# TASK 1: BINARY SEARCH AND LINEAR SEARCH

ids = sorted(t["transactionId"] for t in transactions)

def binary_search(arr, target):
    low, high = 0, len(arr)-1
    count = 0
    while low <= high:
        mid = (low+high)//2
        count += 1
        if arr[mid] == target:
            return mid, count
        elif arr[mid] < target:
            low = mid+1
        else:
            high = mid-1
    return -1, count

def linear_search(arr, target):
    count = 0
    for i, value in enumerate(arr):
        count += 1
        if value == target:
            return i, count
    return -1, count

print("\nTASK 1: SEARCHING")
print("Best Binary:", binary_search(ids, ids[len(ids)//2]))
print("Worst Binary:", binary_search(ids, 100001))
print("Best Linear:", linear_search(ids, ids[0]))
print("Worst Linear:", linear_search(ids, 100001))

targets = ids[::100]
binary_counts = [binary_search(ids, x)[1] for x in targets]
linear_counts = [linear_search(ids, x)[1] for x in targets]

print("Average Binary Comparisons:", round(sum(binary_counts)/len(binary_counts), 2))
print("Average Linear Comparisons:", round(sum(linear_counts)/len(linear_counts), 2))

# TASK 2: INSERTION SORT AND MERGE SORT

def insertion_sort(arr):
    arr = arr.copy()
    for i in range(1, len(arr)):
        key = arr[i]
        j = i-1
        while j >= 0 and arr[j]["postingDate"] > key["postingDate"]:
            arr[j+1] = arr[j]
            j -= 1
        arr[j+1] = key
    return arr

def merge_sort(arr):
    if len(arr) <= 1:
        return arr
    mid = len(arr)//2
    left = merge_sort(arr[:mid])
    right = merge_sort(arr[mid:])
    result = []
    i = j = 0
    while i < len(left) and j < len(right):
        if left[i]["postingDate"] <= right[j]["postingDate"]:
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1
    return result + left[i:] + right[j:]

print("\nTASK 2: SORTING")

statement = [t for t in transactions if t["accountId"] == "A0001"][::-1]

start = time.perf_counter()
insertion_result = insertion_sort(statement)
insertion_time = time.perf_counter()-start

start = time.perf_counter()
merge_result = merge_sort(statement)
merge_time = time.perf_counter()-start

print("Customer Statement Records:", len(statement))
print("Insertion Sort Time:", round(insertion_time, 6))
print("Merge Sort Time:", round(merge_time, 6))
print("Insertion Sorted:", insertion_result == merge_result)
print("First 5 Sorted Dates:", [t["postingDate"] for t in merge_result[:5]])

# Stability demonstration
sample = [
    {"transactionId": 1, "postingDate": "2026-12-01 10:00:00"},
    {"transactionId": 2, "postingDate": "2026-12-01 10:00:00"},
    {"transactionId": 3, "postingDate": "2026-12-01 09:00:00"}
]
print("Stable Sort Order:", [t["transactionId"] for t in merge_sort(sample)])

# TASK 3: DUPLICATE TRANSACTION DETECTION

print("\nTASK 3: DUPLICATE DETECTION")

seen = set()
duplicates = []

for t in transactions:
    timestamp = int(datetime.strptime(
        t["postingDate"], "%Y-%m-%d %H:%M:%S"
    ).timestamp())

    key = (t["accountId"], t["amount"], t["merchant"])

    for sec in range(-60, 61):
        if key + (timestamp+sec,) in seen:
            duplicates.append(t)
            break

    seen.add(key + (timestamp,))

print("Duplicate Transactions:", len(duplicates))
print("Sample Duplicates:", duplicates[:5])

# TASK 4: STACK AND QUEUE

print("\nTASK 4: STACK AND QUEUE")

class Stack:
    def __init__(self):
        self.items = []

    def push(self, item):
        self.items.append(item)

    def pop(self):
        return self.items.pop() if self.items else None

class Queue:
    def __init__(self):
        self.items = []

    def enqueue(self, item):
        self.items.append(item)

    def dequeue(self):
        return self.items.pop(0) if self.items else None

s = Stack()
s.push("Adjustment 101")
s.push("Adjustment 102")
print("Custom Stack:", s.pop())

q = Queue()
q.enqueue("Transaction 101")
q.enqueue("Transaction 102")
print("Custom Queue:", q.dequeue())

builtin_stack = []
builtin_stack.append("Adjustment 101")
builtin_stack.append("Adjustment 102")
print("Built-in Stack:", builtin_stack.pop())

builtin_queue = deque()
builtin_queue.append("Transaction 101")
builtin_queue.append("Transaction 102")
print("Built-in Queue:", builtin_queue.popleft())

# TASK 5: DIVIDE AND CONQUER MINIMUM AND MAXIMUM

print("\nTASK 5: MINIMUM AND MAXIMUM")

def divide_min_max(arr, low, high):
    if low == high:
        return arr[low], arr[low]

    if high == low+1:
        return min(arr[low], arr[high]), max(arr[low], arr[high])

    mid = (low+high)//2
    min1, max1 = divide_min_max(arr, low, mid)
    min2, max2 = divide_min_max(arr, mid+1, high)

    return min(min1, min2), max(max1, max2)

amounts = [t["amount"] for t in transactions]

start = time.perf_counter()
minimum, maximum = divide_min_max(amounts, 0, len(amounts)-1)
dc_time = time.perf_counter()-start

start = time.perf_counter()
brute_min = min(amounts)
brute_max = max(amounts)
brute_time = time.perf_counter()-start

print("Divide and Conquer Min:", minimum)
print("Divide and Conquer Max:", maximum)
print("Brute Force Min:", brute_min)
print("Brute Force Max:", brute_max)
print("Divide and Conquer Time:", round(dc_time, 6))
print("Brute Force Time:", round(brute_time, 6))
print("Results Match:", minimum == brute_min and maximum == brute_max)
print("\nALL SET 2 TASKS COMPLETED!")
