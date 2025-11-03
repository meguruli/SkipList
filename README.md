# SkipList - Skip List Data Structure Implementation

A high-performance skip list data structure implemented in MoonBit language, supporting generic types and multiple operations.

## Features

- **High Performance**: Average O(log n) time complexity for search, insert, and delete operations
- **Generic Support**: Supports any type that implements the `Compare` trait
- **Auto-sorting**: Elements are automatically maintained in ascending order
- **Deduplication**: Automatically handles duplicate elements
- **Range Queries**: Supports efficient range queries and prefix queries
- **Batch Operations**: Supports batch insert and delete operations
- **Iterator**: Provides iterator interface for traversal

## Basic Operations

### Creation and Initialization

```moonbit
test "Create and initialize skip list" {
  // Create a new skip list
  let list : @SkipList.T[Int] = @SkipList.new()

  // Check if empty
  assert_true(list.is_empty())

  // Get element count
  assert_eq(list.len(), 0)

  // Get current level
  assert_eq(list.current_level(), 1)

  // Convert to array
  let arr = list.to_array()
  assert_eq(arr.length(), 0)
}
```

### Insert and Search

```moonbit
test "Insert and search operations" {
  let list : @SkipList.T[Int] = @SkipList.new()

  // Insert elements
  assert_true(list.insert(5))
  assert_true(list.insert(3))
  assert_true(list.insert(7))

  // Check if elements exist
  assert_true(list.contains(5))
  assert_false(list.contains(10))

  // Get specific element
  assert_eq(list.get(5), Some(5))
  assert_eq(list.get(10), None)

  // Get first (minimum) element
  assert_eq(list.first(), Some(3))

  // Verify length
  assert_eq(list.len(), 3)
}
```

### Delete Operations

```moonbit
test "Delete operations" {
  let list : @SkipList.T[Int] = @SkipList.new()

  // First insert some elements
  list.insert(1) |> ignore
  list.insert(3) |> ignore
  list.insert(5) |> ignore
  list.insert(7) |> ignore
  assert_eq(list.len(), 4)

  // Delete existing element
  assert_true(list.remove(5))
  assert_false(list.contains(5))
  assert_eq(list.len(), 3)

  // Deleting non-existent element returns false
  assert_false(list.remove(10))
  assert_eq(list.len(), 3) // Length unchanged

  // Verify other elements still exist
  assert_true(list.contains(1))
  assert_true(list.contains(3))
  assert_true(list.contains(7))
}
```

### Range Queries

```moonbit
test "Range query operations" {
  let list : @SkipList.T[Int] = @SkipList.new()

  // Insert more elements
  let values = [1, 3, 5, 7, 9, 11, 13, 15]
  for value in values {
      list.insert(value) |> ignore
  }
  assert_eq(list.len(), 8)

  // Range query [start, end] inclusive boundaries
  let range = list.range_query(3, 9)
  assert_eq(range.length(), 4) // 3, 5, 7, 9

  // Verify results are ordered
  for i in 0..<(range.length() - 1) {
      assert_true(range[i] <= range[i + 1])
  }

  // Test other ranges
  let range2 = list.range_query(1, 5)
  assert_eq(range2.length(), 3) // 1, 3, 5

  let range3 = list.range_query(10, 20)
  assert_eq(range3.length(), 3) // 11, 13, 15
}
```

### String Prefix Queries

```moonbit
test "String prefix queries" {
  // Create string skip list
  let string_list : @SkipList.T[String] = @SkipList.new()
  let strings = ["apple", "banana", "cherry", "date", "elderberry"]
  for s in strings {
      string_list.insert(s) |> ignore
  }
  assert_eq(string_list.len(), 5)

  // Prefix range query
  let prefix_range = string_list.prefix_range_query("b", "d")
  assert_eq(prefix_range.length(), 2) // "banana", "cherry"

  // Verify string operations
  assert_true(string_list.contains("banana"))
  assert_false(string_list.contains("grape"))

  // Test string replacement
  assert_true(string_list.replace("cherry", "coconut"))
  assert_false(string_list.contains("cherry"))
  assert_true(string_list.contains("coconut"))
}
```

### Replace Operations

```moonbit
test "Replace operations" {
  let list : @SkipList.T[Int] = @SkipList.new()

  // First insert some elements
  list.insert(1) |> ignore
  list.insert(3) |> ignore
  list.insert(5) |> ignore
  assert_eq(list.len(), 3)

  // Replace existing element
  assert_true(list.replace(3, 4))
  assert_false(list.contains(3))
  assert_true(list.contains(4))
  assert_eq(list.len(), 3) // Length unchanged

  // Replacing non-existent element fails
  assert_false(list.replace(2, 6))
  assert_eq(list.len(), 3)

  // Replacing with existing element fails
  assert_false(list.replace(1, 5))
  assert_eq(list.len(), 3)

  // Replacing with same value succeeds
  assert_true(list.replace(5, 5))
  assert_eq(list.len(), 3)
}
```

### Batch Operations

```moonbit
test "Batch operations" {
  let list : @SkipList.T[Int] = @SkipList.new()

  // Batch insert
  let to_insert = [1, 2, 3, 4, 5]
  let inserted_count = list.insert_all(to_insert)
  assert_eq(inserted_count, 5)
  assert_eq(list.len(), 5)

  // Batch insert duplicate elements
  let duplicates = [1, 3, 5, 7]
  let duplicate_count = list.insert_all(duplicates)
  assert_eq(duplicate_count, 1) // Only 7 is new
  assert_eq(list.len(), 6)

  // Batch delete
  let to_remove = [2, 4, 6, 8]
  let removed_count = list.remove_all(to_remove)
  assert_eq(removed_count, 2) // Only 2 and 4 exist
  assert_eq(list.len(), 4)

  // Verify remaining elements
  assert_true(list.contains(1))
  assert_true(list.contains(3))
  assert_true(list.contains(5))
  assert_true(list.contains(7))
}
```

### Iterator

```moonbit
test "Iterator functionality" {
  let list : @SkipList.T[Int] = @SkipList.new()

  // Iterator for empty list
  let empty_iter = list.iterator()
  assert_false(empty_iter.has_next())
  assert_eq(empty_iter.next(), None)

  // Insert elements
  let values = [3, 1, 4, 1, 5, 9]
  for value in values {
      list.insert(value) |> ignore
  }
  assert_eq(list.len(), 5) // 5 elements after deduplication

  // Create iterator
  let iter = list.iterator()
  let collected = Array::new()

  // Traverse all elements
  while iter.has_next() {
      match iter.next() {
          Some(value) => collected.push(value)
          None => break
      }
  }

  // Verify collected element count
  assert_eq(collected.length(), 5)

  // Verify iterator returns elements in order
  for i in 0..<(collected.length() - 1) {
      assert_true(collected[i] <= collected[i + 1])
  }
}
```

### Array Conversion

```moonbit
test "Array conversion" {
  let list : @SkipList.T[Int] = @SkipList.new()

  // Insert some elements
  let values = [3, 1, 4, 1, 5, 9, 2, 6]
  for value in values {
      list.insert(value) |> ignore
  }
  assert_eq(list.len(), 7) // 7 elements after deduplication

  // Convert to array
  let arr = list.to_array()
  assert_eq(arr.length(), list.len())
  assert_eq(arr.length(), 7)

  // Verify array is ordered
  for i in 0..<(arr.length() - 1) {
      assert_true(arr[i] <= arr[i + 1])
  }

  // Verify specific elements
  assert_eq(arr[0], 1)
  assert_eq(arr[1], 2)
  assert_eq(arr[2], 3)
  assert_eq(arr[3], 4)
  assert_eq(arr[4], 5)
  assert_eq(arr[5], 6)
  assert_eq(arr[6], 9)
}
```

### Clear Operations

```moonbit
test "Clear operations" {
  let list : @SkipList.T[Int] = @SkipList.new()

  // First insert some elements
  list.insert(1) |> ignore
  list.insert(3) |> ignore
  list.insert(5) |> ignore
  assert_eq(list.len(), 3)
  assert_false(list.is_empty())

  // Clear skip list
  list.clear()
  assert_eq(list.len(), 0)
  assert_true(list.is_empty())
  assert_eq(list.current_level(), 1)
  assert_eq(list.first(), None)

  // Can insert again after clearing
  assert_true(list.insert(10))
  assert_eq(list.len(), 1)
  assert_true(list.contains(10))
}
```

## Supported Data Types

The skip list supports any type that implements the `Compare` trait:

- **Integers**: `Int`, `Int64`, etc.
- **Floating-point numbers**: `Double`, `Float`, etc.
- **Strings**: `String`
- **Custom types**: As long as they implement the `Compare` trait

## Performance Characteristics

- **Time Complexity**:
  - Search: O(log n) average case
  - Insert: O(log n) average case
  - Delete: O(log n) average case
  - Range query: O(log n + k) where k is the number of results

- **Space Complexity**: O(n) where n is the number of elements

- **Auto-balancing**: Skip list automatically maintains balance through random level assignment

## Edge Case Handling

```moonbit
test "Edge case handling" {
  let list : @SkipList.T[Int] = @SkipList.new()

  // Test boundary values
  assert_true(list.insert(0))
  assert_true(list.insert(-1))
  assert_true(list.insert(1000))
  assert_eq(list.len(), 3)

  // Test duplicate insertion
  assert_false(list.insert(0))
  assert_false(list.insert(-1))
  assert_false(list.insert(1000))
  assert_eq(list.len(), 3) // Length unchanged

  // Test deleting non-existent elements
  assert_false(list.remove(999))
  assert_false(list.remove(-999))
  assert_eq(list.len(), 3)

  // Test range query edge cases
  let empty_range = list.range_query(500, 600)
  assert_eq(empty_range.length(), 0)
  
  let single_range = list.range_query(0, 0)
  assert_eq(single_range.length(), 1)
  assert_eq(single_range[0], 0)

  // Test negative range queries
  let negative_range = list.range_query(-5, 5)
  assert_eq(negative_range.length(), 2) // -1, 0
}
```

- **Empty skip list**: All operations safely execute on empty skip lists
- **Duplicate elements**: Automatic deduplication, duplicate insertion returns false
- **Negative number support**: Full support for negative number operations
- **Boundary values**: Supports extreme values (such as -999, 1000, etc.)

## Usage Examples

```moonbit
test "Complete usage example" {
  // Create skip list and insert data
  let list : @SkipList.T[Int] = @SkipList.new()
  let data = [3, 1, 4, 1, 5, 9, 2, 6]
  for value in data {
      list.insert(value) |> ignore
  }

  // Verify sorting and deduplication
  assert_eq(list.len(), 7) // 7 elements after deduplication
  let arr = list.to_array()
  // arr = [1, 2, 3, 4, 5, 6, 9]

  // Verify array contents
  assert_eq(arr[0], 1)
  assert_eq(arr[1], 2)
  assert_eq(arr[2], 3)
  assert_eq(arr[3], 4)
  assert_eq(arr[4], 5)
  assert_eq(arr[5], 6)
  assert_eq(arr[6], 9)

  // Range query
  let range = list.range_query(2, 6)
  assert_eq(range.length(), 5) // [2, 3, 4, 5, 6]
  assert_eq(range[0], 2)
  assert_eq(range[1], 3)
  assert_eq(range[2], 4)
  assert_eq(range[3], 5)
  assert_eq(range[4], 6)

  // Delete operation
  list.remove(4) |> ignore
  assert_false(list.contains(4))
  assert_eq(list.len(), 6)

  // Verify state after deletion
  let new_arr = list.to_array()
  assert_eq(new_arr.length(), 6)
  assert_false(new_arr.contains(4))
}
```

## Testing

The project includes a complete test suite covering all major functionality:

- Basic operation tests
- Edge case tests
- Performance tests
- String operation tests
- Negative number support tests

Run tests:
```bash
moon test
```

## Implementation Details

- **Maximum levels**: 16 levels
- **Probability factor**: 0.5 (P value)
- **Random number generation**: Based on linear congruential generator
- **Memory management**: Automatic node memory management
- **Type safety**: Compile-time type checking
