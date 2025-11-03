///|
test "empty skiplist properties" {
  let list : @SkipList.T[Int] = @SkipList.new()
  assert_true(list.is_empty())
  assert_eq(list.len(), 0)
  assert_eq(list.current_level(), 1)
  assert_eq(list.first(), None)

  // 转换为数组
  let arr = list.to_array()
  assert_eq(arr.length(), 0)
}

///|
test "basic insert and contains" {
  let list = @SkipList.new()

  // 初始状态检查
  assert_true(list.is_empty())
  assert_eq(list.len(), 0)
  assert_eq(list.first(), None)

  

  



  // 插入单个元素
  assert_true(list.insert(5))

  // 检查插入后的状态
  assert_false(list.is_empty())
  assert_eq(list.len(), 1)
  assert_true(list.contains(5))
  assert_eq(list.first(), Some(5))

  // 测试重复插入相同元素应返回false
  assert_false(list.insert(5))
  assert_eq(list.len(), 1) // 长度不应变化

  // 测试列表不包含未插入的元素
  assert_false(list.contains(10))

  // 插入另一个元素
  assert_true(list.insert(3))
  assert_eq(list.len(), 2)
  assert_true(list.contains(3))

  // 验证有序性 - 首个元素应是最小值
  assert_eq(list.first(), Some(3))

  // 转换为数组检查所有元素
  let arr = list.to_array()
  assert_eq(arr.length(), 2)
  assert_eq(arr[0], 3)
  assert_eq(arr[1], 5)

  // 验证get操作
  assert_eq(list.get(3), Some(3))
  assert_eq(list.get(5), Some(5))
  assert_eq(list.get(4), None)
}

///|
test "multiple insertions and ordering" {
  let list = @SkipList.new()

  // 插入多个元素
  let values = [3, 1, 4, 1, 5, 9, 2, 6]
  for value in values {
    list.insert(value) |> ignore
  }

  // 检查长度（去重后应该是7个元素）
  assert_eq(list.len(), 7)

  // 检查所有元素都存在
  assert_true(list.contains(1))
  assert_true(list.contains(2))
  assert_true(list.contains(3))
  assert_true(list.contains(4))
  assert_true(list.contains(5))
  assert_true(list.contains(6))
  assert_true(list.contains(9))

  // 转换为数组并检查排序
  let arr = list.to_array()
  assert_eq(arr.length(), 7)

  // 验证数组是有序的
  for i in 0..<(arr.length() - 1) {
    assert_true(arr[i] <= arr[i + 1])
  }
}

///|
test "remove operations" {
  let list = @SkipList.new()

  // 插入元素
  list.insert(1) |> ignore
  list.insert(3) |> ignore
  list.insert(5) |> ignore
  list.insert(7) |> ignore
  assert_eq(list.len(), 4)

  // 删除存在的元素
  assert_true(list.remove(3))
  assert_eq(list.len(), 3)
  assert_false(list.contains(3))
  assert_true(list.contains(1))
  assert_true(list.contains(5))
  assert_true(list.contains(7))

  // 删除不存在的元素
  assert_false(list.remove(2))
  assert_eq(list.len(), 3)

  // 删除所有剩余元素
  assert_true(list.remove(1))
  assert_true(list.remove(5))
  assert_true(list.remove(7))
  assert_eq(list.len(), 0)
  assert_true(list.is_empty())
}

///|
test "get and first operations" {
  let list = @SkipList.new()

  // 空列表
  assert_eq(list.first(), None)
  assert_eq(list.get(5), None)

  // 插入元素
  list.insert(3) |> ignore
  list.insert(1) |> ignore
  list.insert(5) |> ignore

  // 检查first元素（应该是最小的）
  assert_eq(list.first(), Some(1))

  // 检查get操作
  assert_eq(list.get(1), Some(1))
  assert_eq(list.get(3), Some(3))
  assert_eq(list.get(5), Some(5))
  assert_eq(list.get(2), None)
  assert_eq(list.get(6), None)
}

///|
test "range query" {
  let list = @SkipList.new()

  // 插入元素
  let values = [1, 3, 5, 7, 9, 11, 13, 15]
  for value in values {
    list.insert(value) |> ignore
  }

  // 测试范围查询
  let range1 = list.range_query(3, 9)
  assert_eq(range1.length(), 4) // 3, 5, 7, 9
  let range2 = list.range_query(1, 5)
  assert_eq(range2.length(), 3) // 1, 3, 5
  let range3 = list.range_query(10, 20)
  assert_eq(range3.length(), 3) // 11, 13, 15
  let range4 = list.range_query(2, 4)
  assert_eq(range4.length(), 1) // 3

  // 验证范围查询结果是有序的
  for i in 0..<(range1.length() - 1) {
    assert_true(range1[i] <= range1[i + 1])
  }
}

///|
test "replace operations" {
  let list = @SkipList.new()

  // 插入元素
  list.insert(1) |> ignore
  list.insert(3) |> ignore
  list.insert(5) |> ignore
  assert_eq(list.len(), 3)

  // 替换存在的元素
  assert_true(list.replace(3, 4))
  assert_eq(list.len(), 3)
  assert_false(list.contains(3))
  assert_true(list.contains(4))

  // 替换不存在的元素应该失败
  assert_false(list.replace(2, 6))
  assert_eq(list.len(), 3)

  // 替换为已存在的元素应该失败
  assert_false(list.replace(1, 5))
  assert_eq(list.len(), 3)

  // 替换为相同值应该成功
  assert_true(list.replace(5, 5))
  assert_eq(list.len(), 3)
}

///|
test "batch operations" {
  let list = @SkipList.new()

  // 批量插入
  let to_insert = [1, 2, 3, 4, 5]
  let inserted_count = list.insert_all(to_insert)
  assert_eq(inserted_count, 5)
  assert_eq(list.len(), 5)

  // 批量插入重复元素
  let duplicates = [1, 3, 5, 7]
  let duplicate_count = list.insert_all(duplicates)
  assert_eq(duplicate_count, 1) // 只有7是新的
  assert_eq(list.len(), 6)

  // 批量删除
  let to_remove = [2, 4, 6, 8]
  let removed_count = list.remove_all(to_remove)
  assert_eq(removed_count, 2) // 只有2和4存在
  assert_eq(list.len(), 4)
}

///|
test "iterator functionality" {
  let list = @SkipList.new()

  // 空列表的迭代器
  let empty_iter = list.iterator()
  assert_false(empty_iter.has_next())
  assert_eq(empty_iter.next(), None)

  // 插入元素
  let values = [3, 1, 4, 1, 5, 9]
  for value in values {
    list.insert(value) |> ignore
  }

  // 测试迭代器
  let iter = list.iterator()
  let collected = Array::new()
  while iter.has_next() {
    match iter.next() {
      Some(value) => collected.push(value)
      None => break
    }
  }
  assert_eq(collected.length(), 5) // 去重后5个元素

  // 验证迭代器返回的元素是有序的
  for i in 0..<(collected.length() - 1) {
    assert_true(collected[i] <= collected[i + 1])
  }
}

///|
test "clear operation" {
  let list = @SkipList.new()

  // 插入元素
  list.insert(1) |> ignore
  list.insert(3) |> ignore
  list.insert(5) |> ignore
  assert_eq(list.len(), 3)
  assert_false(list.is_empty())

  // 清空
  list.clear()
  assert_eq(list.len(), 0)
  assert_true(list.is_empty())
  assert_eq(list.current_level(), 1)
  assert_eq(list.first(), None)

  // 清空后可以重新插入
  assert_true(list.insert(10))
  assert_eq(list.len(), 1)
  assert_true(list.contains(10))
}

///|
test "edge cases and error handling" {
  let list = @SkipList.new()

  // 测试边界值
  assert_true(list.insert(0))
  assert_true(list.insert(-1))
  assert_true(list.insert(1000))

  // 测试重复插入
  assert_false(list.insert(0))
  assert_false(list.insert(-1))
  assert_false(list.insert(1000))

  // 测试删除不存在的元素
  assert_false(list.remove(999))
  assert_false(list.remove(-999))

  // 测试范围查询的边界情况
  let empty_range = list.range_query(500, 600)
  assert_eq(empty_range.length(), 0)
  let single_range = list.range_query(0, 0)
  assert_eq(single_range.length(), 1)
  assert_eq(single_range[0], 0)
}

///|
test "string elements" {
  let list = @SkipList.new()

  // 插入字符串
  let strings = ["apple", "banana", "cherry", "date", "elderberry"]
  for s in strings {
    list.insert(s) |> ignore
  }
  assert_eq(list.len(), 5)
  assert_true(list.contains("banana"))
  assert_false(list.contains("grape"))

  // 测试字符串的范围查询
  let range = list.prefix_range_query("b", "d")
  assert_eq(range.length(), 2) // "banana", "cherry"

  // 测试字符串的替换
  assert_true(list.replace("cherry", "coconut"))
  assert_false(list.contains("cherry"))
  assert_true(list.contains("coconut"))
}

///|
test "negative numbers" {
  let list = @SkipList.new()

  // 插入负数
  let negatives = [-5, -3, -1, -7, -9]
  for n in negatives {
    list.insert(n) |> ignore
  }
  assert_eq(list.len(), 5)

  // 验证排序
  let arr = list.to_array()
  for i in 0..<(arr.length() - 1) {
    assert_true(arr[i] <= arr[i + 1])
  }

  // 测试范围查询
  let range = list.range_query(-6, -2)
  assert_eq(range.length(), 2) // 只包含 -5, -3
}
