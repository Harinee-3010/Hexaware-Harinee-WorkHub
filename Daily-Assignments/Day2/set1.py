import random
import time
from collections import deque

random.seed(42)

# TASK 1: BINARY SEARCH TREE OF PRODUCT CATEGORIES
print("\nTASK 1: BST OF PRODUCT CATEGORIES")

class Node:
    def __init__(self, key):
        self.key = key
        self.left = None
        self.right = None

class BST:
    def __init__(self):
        self.root = None

    def insert(self, key):
        if self.root is None:
            self.root = Node(key)
            return
        cur = self.root
        while True:
            if key < cur.key:
                if cur.left is None:
                    cur.left = Node(key)
                    return
                cur = cur.left
            elif key > cur.key:
                if cur.right is None:
                    cur.right = Node(key)
                    return
                cur = cur.right
            else:
                return  # ignore duplicates

    def search(self, key):
        cur = self.root
        steps = 0
        while cur:
            steps += 1
            if key == cur.key:
                return True, steps
            cur = cur.left if key < cur.key else cur.right
        return False, steps

def inorder(n, out):
    if n:
        inorder(n.left, out)
        out.append(n.key)
        inorder(n.right, out)
    return out

def preorder(n, out):
    if n:
        out.append(n.key)
        preorder(n.left, out)
        preorder(n.right, out)
    return out

def postorder(n, out):
    if n:
        postorder(n.left, out)
        postorder(n.right, out)
        out.append(n.key)
    return out

categories = ["Electronics", "Books", "Toys", "Fashion", "Grocery",
              "Beauty", "Sports", "Furniture", "Appliances", "Garden",
              "Pet Supplies", "Stationery", "Automotive", "Jewellery",
              "Footwear"]
tree = BST()
for c in categories:
    tree.insert(c)

print("Inorder   :", inorder(tree.root, []))
print("Preorder  :", preorder(tree.root, []))
print("Postorder :", postorder(tree.root, []))
print("Search 'Toys':", tree.search("Toys"))
print("Search 'Music':", tree.search("Music"))

# TASK 2: HASH TABLE WITH CHAINING VS BUILT-IN HASH MAP
print("\nTASK 2: SKU LOOK-UP USING HASHING")

class ChainedHashTable:
    def __init__(self, size=11):
        self.size = size
        self.buckets = [[] for _ in range(size)]

    def _hash(self, key):
        h = 0
        for ch in key:
            h = (h * 31 + ord(ch)) % self.size
        return h

    def put(self, key, value):
        bucket = self.buckets[self._hash(key)]
        for pair in bucket:
            if pair[0] == key:
                pair[1] = value
                return
        bucket.append([key, value])

    def get(self, key):
        for k, v in self.buckets[self._hash(key)]:
            if k == key:
                return v
        return None

# Collision demonstration: a small table forces two SKUs into one bucket
demo = ChainedHashTable(5)
for code, item in [("SKU-101", "Phone"), ("SKU-102", "Charger"),
                   ("SKU-103", "Earbuds"), ("SKU-104", "Cable"),
                   ("SKU-105", "Case"), ("SKU-106", "Stand")]:
    demo.put(code, item)
for i, bucket in enumerate(demo.buckets):
    print("Bucket", i, "->", bucket)
print("Collision: SKU-101 and SKU-106 both hash to bucket",
      demo._hash("SKU-101"), "and", demo._hash("SKU-106"))

# Compare for 100,000 SKUs
N = 100000
skus = ["SKU-" + str(100000 + i) for i in range(N)]

table = ChainedHashTable(size=50021)
for s in skus:
    table.put(s, s[-3:])
builtin = {s: s[-3:] for s in skus}

lookups = random.sample(skus, 100000)

start = time.perf_counter()
for s in lookups:
    table.get(s)
chain_time = time.perf_counter() - start

start = time.perf_counter()
for s in lookups:
    builtin.get(s)
dict_time = time.perf_counter() - start

start = time.perf_counter()
for s in lookups[:200]:
    skus.index(s)
list_time = (time.perf_counter() - start) * (N / 200)

print("Custom Chaining Time (100000):", round(chain_time, 5))
print("Built-in dict Time (100000)  :", round(dict_time, 5))
print("List Scan Time (estimated)   :", round(list_time, 5))

# TASK 3: MICROSERVICE DEPENDENCY GRAPH
print("\nTASK 3: DEPLOYMENT ORDER USING GRAPH")

# edge A -> B means A must be deployed before B
deps = {
    "config": ["auth", "inventory"],
    "auth": ["cart", "pricing"],
    "inventory": ["pricing"],
    "pricing": ["cart"],
    "cart": ["checkout"],
    "checkout": [],
}

def bfs_deploy_order(graph):
    indeg = {u: 0 for u in graph}
    for u in graph:
        for v in graph[u]:
            indeg[v] += 1
    q = deque([u for u in graph if indeg[u] == 0])
    order = []
    while q:
        u = q.popleft()
        order.append(u)
        for v in graph[u]:
            indeg[v] -= 1
            if indeg[v] == 0:
                q.append(v)
    return order if len(order) == len(graph) else None

def dfs_deploy_order(graph):
    visited, order = set(), []
    def visit(u):
        visited.add(u)
        for v in graph[u]:
            if v not in visited:
                visit(v)
        order.append(u)
    for u in graph:
        if u not in visited:
            visit(u)
    return order[::-1]

def has_cycle(graph):
    WHITE, GRAY, BLACK = 0, 1, 2
    colour = {u: WHITE for u in graph}
    def visit(u):
        colour[u] = GRAY
        for v in graph[u]:
            if colour[v] == GRAY:
                return True
            if colour[v] == WHITE and visit(v):
                return True
        colour[u] = BLACK
        return False
    return any(colour[u] == WHITE and visit(u) for u in graph)

print("BFS (Kahn) Deployment Order:", bfs_deploy_order(deps))
print("DFS Deployment Order       :", dfs_deploy_order(deps))
print("Circular Dependency?       :", has_cycle(deps))

deps_bad = {k: list(v) for k, v in deps.items()}
deps_bad["checkout"].append("pricing")   # checkout -> pricing creates a loop
print("After adding checkout -> pricing:")
print("Circular Dependency?       :", has_cycle(deps_bad))
print("BFS Deployment Order       :", bfs_deploy_order(deps_bad))

# TASK 4: BUSIEST 3-HOUR WINDOW (SLIDING WINDOW)
print("\nTASK 4: BUSIEST 3-HOUR WINDOW")

rpm = [120, 90, 70, 60, 55, 80, 150, 300, 520, 610, 580, 540,
       500, 530, 560, 620, 700, 760, 820, 790, 640, 420, 260, 160]

def busiest_window(data, k):
    window = sum(data[:k])
    best, best_start = window, 0
    for i in range(k, len(data)):
        window += data[i] - data[i - k]
        if window > best:
            best, best_start = window, i - k + 1
    return best_start, best

s, total = busiest_window(rpm, 3)
print("Requests per minute (24 hrs):", rpm)
print("Busiest window: hour %d to hour %d" % (s, s + 2))
print("Window values :", rpm[s:s + 3])
print("Total RPM in window:", total, "| Average:", round(total / 3, 2))

# TASK 5: TWO POINTERS - GIFT CARD PAIRS
print("\nTASK 5: GIFT-CARD PAIRS USING TWO POINTERS")

def pairs_with_sum(arr, target):
    left, right = 0, len(arr) - 1
    result = []
    while left < right:
        total = arr[left] + arr[right]
        if total == target:
            result.append((arr[left], arr[right]))
            left += 1
            right -= 1
            while left < right and arr[left] == arr[left - 1]:
                left += 1
            while left < right and arr[right] == arr[right + 1]:
                right -= 1
        elif total < target:
            left += 1
        else:
            right -= 1
    return result

orders = [100, 150, 200, 250, 300, 350, 400, 450, 500, 550, 600, 700]
gift = 750
print("Sorted order values:", orders)
print("Gift-card value    :", gift)
print("Pairs found        :", pairs_with_sum(orders, gift))

print("\nALL SET 1 TASKS COMPLETED!")
