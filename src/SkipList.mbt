// Copyright 2025 International Digital Economy Academy
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

///|
/// 跳表的最大层数
const MAX_LEVEL = 16

///|
let rng : @random.Rand = @random.Rand::new()

///|
/// 控制新节点层数的概率因子(P)，通常为0.25或0.5
const P = 0.5

///|
pub fn[A] new() -> T[A] {
  // 创建头节点，头节点的 value 为 None，forward 数组长度为 MAX_LEVEL，初始都为 None
  let forward = Array::make(MAX_LEVEL, None)
  let head = Node::{ value: None, forward }
  T::{ head: Some(head), level: 1, size: 0 }
}

///|
/// 跳表是否为空
pub fn[A] is_empty(self : T[A]) -> Bool {
  self.size == 0
}

///|
/// 跳表元素数量
pub fn[A] len(self : T[A]) -> Int {
  self.size
}

///|
/// 跳表当前层数
pub fn[A] current_level(self : T[A]) -> Int {
  self.level
}

///|
/// 清空跳表
pub fn[A] clear(self : T[A]) -> Unit {
  let forward = Array::make(MAX_LEVEL, None)
  let head = Node::{ value: None, forward }
  self.head = Some(head)
  self.level = 1
  self.size = 0
}

///|
/// 随机数生成器（基于线性同余生成器）
pub fn[A] random_f(self : T[A]) -> Double {
  // 引用 self 以避免未使用参数的告警
  ignore(self.size)
  let r = rng.uint(limit=10000000)
  r.to_double() / 10000000.0
}

///|
/// 随机生成新节点层数
pub fn[A] random_level(self : T[A]) -> Int {
  let mut level = 1
  // 以概率P向上增加层数，不超过MAX_LEVEL
  while level < MAX_LEVEL && self.random_f() < P {
    level += 1
  }
  level
}

///|
/// 查找跳表中是否存在指定值
pub fn[A : Compare] contains(self : T[A], value : A) -> Bool {
  // 检查头节点是否存在
  match self.head {
    None => return false
    Some(head) => {
      let mut current = head

      // 从最高层开始查找
      let mut i = self.level - 1
      while i >= 0 {
        // 在当前层寻找小于目标值的最右节点
        let mut found_next = false
        while true {
          match current.forward.get(i) {
            None => break
            Some(None) => break
            Some(Some(next)) =>
              match next.value {
                None => break
                Some(next_value) =>
                  if next_value < value {
                    current = next
                    found_next = true
                  } else {
                    break
                  }
              }
          }
          if !found_next {
            break
          }
        }

        // 移至下一层
        i -= 1
      }

      // 检查当前节点的后继是否是目标值
      match current.forward.get(0) {
        None => return false
        Some(None) => return false
        Some(Some(next)) =>
          match next.value {
            None => return false
            Some(next_value) => return next_value == value
          }
      }
    }
  }
}

///|
/// 插入一个值到跳表中
/// 如果值已存在，返回 false；插入成功则返回 true
pub fn[A : Compare] insert(self : T[A], value : A) -> Bool {
  match self.head {
    None => return false
    Some(head) => {
      // 创建更新数组，记录每一层需要更新的节点
      let update = Array::make(MAX_LEVEL, None)
      let mut current = head

      // 从最高层开始查找插入位置
      let mut i = self.level - 1
      while i >= 0 {
        // 找到小于待插入值的最右节点
        let mut continue_search = true
        while continue_search {
          match current.forward.get(i) {
            None => continue_search = false
            Some(None) => continue_search = false
            Some(Some(next)) =>
              match next.value {
                None => continue_search = false
                Some(next_value) =>
                  if next_value < value {
                    current = next
                  } else {
                    continue_search = false
                  }
              }
          }
        }

        // 记录需要更新的节点
        update[i] = Some(current)
        i -= 1
      }

      // 检查是否已存在
      match current.forward.get(0) {
        Some(Some(next)) =>
          match next.value {
            Some(next_value) =>
              if next_value == value {
                return false // 值已存在，不需要插入
              }
            None => () // next.value 为 None，什么都不做
          }
        Some(None) => () // forward[0] 为 None，什么都不做
        None => () // get(0) 为 None，什么都不做
      }

      // 随机生成新节点的层数
      let new_level = self.random_level()

      // 如果新层数大于当前最大层数，更新跳表层数
      if new_level > self.level {
        for i in self.level..<new_level {
          update[i] = Some(head)
        }
        self.level = new_level
      }

      // 创建新节点
      let forward = Array::make(MAX_LEVEL, None)
      let new_node = Node::{ value: Some(value), forward }

      // 更新前向指针
      i = 0
      while i < new_level {
        match update[i] {
          Some(node) => {
            match node.forward.get(i) {
              Some(next) => new_node.forward[i] = next
              _ => ()
            }
            node.forward[i] = Some(new_node)
          }
          None => ()
        }
        i += 1
      }

      // 更新跳表大小
      self.size += 1
      return true
    }
  }
}

///|
/// 字符串前缀范围查询
/// start_prefix: 起始前缀（包含）
/// end_prefix: 结束前缀（不包含）
pub fn prefix_range_query(
  self : T[String],
  start_prefix : String,
  end_prefix : String,
) -> Array[String] {
  let result = Array::new()

  // 直接获取所有元素并进行前缀筛选
  let all_items = self.to_array()

  // 遍历所有元素，检查前缀条件
  for item in all_items {

    // 检查首字母是否在范围内 [start_prefix[0], end_prefix[0])
    let first_char_in_range = item.length() > 0 &&
      item[0] >= start_prefix[0] &&
      item[0] < end_prefix[0]

    // 只检查首字母是否在范围内，不再要求以start_prefix开头
    if first_char_in_range {
      result.push(item)
    } else {

    }
  }
  result
}

///|
/// 删除跳表中的指定值
/// 如果值存在并成功删除，返回 true；否则返回 false
pub fn[A : Compare] remove(self : T[A], value : A) -> Bool {
  match self.head {
    None => return false
    Some(head) => {
      // 创建更新数组，记录每一层需要更新的节点
      let update = Array::make(MAX_LEVEL, None)
      let mut current = head

      // 从最高层开始查找删除位置
      let mut i = self.level - 1
      while i >= 0 {
        // 找到小于待删除值的最右节点
        let mut continue_search = true
        while continue_search {
          match current.forward.get(i) {
            None => continue_search = false
            Some(None) => continue_search = false
            Some(Some(next)) =>
              match next.value {
                None => continue_search = false
                Some(next_value) =>
                  if next_value < value {
                    current = next
                  } else {
                    continue_search = false
                  }
              }
          }
        }

        // 记录需要更新的节点
        update[i] = Some(current)
        i -= 1
      }

      // 找到待删除的节点
      let mut target : Node[A]? = None
      match current.forward.get(0) {
        Some(Some(next)) =>
          match next.value {
            Some(next_value) =>
              if next_value == value {
                target = Some(next) // 找到目标节点
              }
            None => () // next.value 为 None，什么都不做
          }
        Some(None) => () // forward[0] 为 None，什么都不做
        None => () // get(0) 为 None，什么都不做
      }

      // 如果找不到待删除节点，返回false
      match target {
        None => return false
        Some(node) => {
          // 更新前向指针，跳过待删除节点
          i = 0
          while i < self.level {
            match update[i] {
              Some(update_node) =>
                match update_node.forward.get(i) {
                  Some(Some(next)) =>
                    if next == node {
                      update_node.forward[i] = node.forward[i]
                    }
                  _ => ()
                }
              None => ()
            }
            i += 1
          }

          // 调整跳表的层数
          while self.level > 1 {
            match head.forward.get(self.level - 1) {
              Some(None) => self.level -= 1
              _ => break
            }
          }

          // 更新跳表大小
          self.size -= 1
          return true
        }
      }
    }
  }
}

///|
/// 获取跳表的第一个元素
pub fn[A] first(self : T[A]) -> A? {
  match self.head {
    None => None
    Some(head) =>
      match head.forward.get(0) {
        Some(Some(node)) => node.value
        _ => None
      }
  }
}

///|
/// 将跳表转换为数组
pub fn[A] to_array(self : T[A]) -> Array[A] {
  let result = Array::new(capacity=self.size)
  match self.head {
    Some(head) => {
      let mut current = head.forward[0]

      // 使用标准 while 循环替代 while let
      while true {
        match current {
          None => break // 到达列表末尾，退出循环
          Some(node) => {
            // 提取节点值并添加到结果数组
            match node.value {
              Some(value) => result.push(value)
              None => () // 添加 None 分支以消除 partial match warning
            }
            // 移动到下一个节点
            current = node.forward[0]
          }
        }
      }
    }
    None => () // 添加 None 分支以消除 partial match warning
  }
  result
}

///|
/// 查找跳表中的元素，返回元素值
pub fn[A : Compare] get(self : T[A], value : A) -> A? {
  match self.head {
    None => None
    Some(head) => {
      let mut current = head

      // 从最高层开始查找
      let mut i = self.level - 1
      while i >= 0 {
        // 在当前层寻找小于目标值的最右节点
        let mut found_next = false
        while true {
          match current.forward.get(i) {
            None => break
            Some(None) => break
            Some(Some(next)) =>
              match next.value {
                None => break
                Some(next_value) =>
                  if next_value < value {
                    current = next
                    found_next = true
                  } else {
                    break
                  }
              }
          }
          if !found_next {
            break
          }
        }

        // 移至下一层
        i -= 1
      }

      // 检查当前节点的后继是否是目标值
      match current.forward.get(0) {
        None => None
        Some(None) => None
        Some(Some(next)) =>
          match next.value {
            None => None
            Some(next_value) =>
              if next_value == value {
                Some(next_value)
              } else {
                None
              }
          }
      }
    }
  }
}

///|
/// 查找跳表中在指定范围内的所有元素
/// start_inclusive: 范围起始值（包含）
/// end_inclusive: 范围结束值（包含）
pub fn[A : Compare] range_query(
  self : T[A],
  start_inclusive : A,
  end_inclusive : A,
) -> Array[A] {
  let result = Array::new()
  match self.head {
    None => return result
    Some(head) => {
      // 找到范围的起点
      let mut current = head
      let mut i = self.level - 1
      while i >= 0 {
        let mut continue_search = true
        while continue_search {
          match current.forward.get(i) {
            None => continue_search = false
            Some(None) => continue_search = false
            Some(Some(next)) =>
              match next.value {
                None => continue_search = false
                Some(value) =>
                  if value < start_inclusive {
                    current = next
                  } else {
                    continue_search = false
                  }
              }
          }
        }
        i -= 1
      }

      // 获取从起点开始到范围结束的所有元素
      match current.forward.get(0) {
        None => ()
        Some(None) => ()
        Some(Some(node)) => {
          let mut current_node = node
          while true {
            match current_node.value {
              None => break
              Some(value) =>
                if value <= end_inclusive {
                  result.push(value)
                  match current_node.forward.get(0) {
                    None => break
                    Some(None) => break
                    Some(Some(next)) => {
                      current_node = next
                      // 安全检查存在问题
                      if current_node == node {
                        break
                      }
                    }
                  }
                } else {
                  break
                }
            }
          }
        }
      }
    }
  }
  result
}

///|
/// 替换跳表中的元素
/// 如果旧值存在并成功替换，返回 true；否则返回 false
pub fn[A : Compare] replace(self : T[A], old_value : A, new_value : A) -> Bool {
  // 先检查新值是否已存在
  if self.contains(new_value) && old_value != new_value {
    return false
  }

  // 再检查旧值是否存在
  if !self.contains(old_value) {
    return false
  }

  // 删除旧值
  if !self.remove(old_value) {
    return false
  }

  // 插入新值
  ignore(self.insert(new_value))
  true
}

///|
/// 批量插入多个元素
pub fn[A : Compare] insert_all(self : T[A], values : Array[A]) -> Int {
  let mut inserted_count = 0
  for value in values {
    if self.insert(value) {
      inserted_count += 1
    }
  }
  inserted_count
}

///|
/// 批量删除多个元素 - 添加更多调试输出
pub fn[A : Compare] remove_all(self : T[A], values : Array[A]) -> Int {
  let mut removed_count = 0
  for value in values {

    // 测试元素是否存在
    let before = self.contains(value)

    // 如果存在，执行详细的删除过程跟踪
    if before {

      // 添加到remove函数的关键步骤输出
      self.remove_with_debug(value) |> ignore
    } else {

    }

    // 检查删除后状态
    let after = self.contains(value)
    if before && !after {
      removed_count += 1
    } else if before && after {

    }
  }
  removed_count
}

///|
/// 带调试输出的删除函数
pub fn[A : Compare] remove_with_debug(self : T[A], value : A) -> Bool {
  match self.head {
    None => return false
    Some(head) => {
      // 创建更新数组，记录每一层需要更新的节点
      let update = Array::make(MAX_LEVEL, None)
      let mut current = head

      // 从最高层开始查找删除位置
      let mut i = self.level - 1
      while i >= 0 {

        // 找到小于待删除值的最右节点
        let mut continue_search = true
        while continue_search {
          match current.forward.get(i) {
            None => continue_search = false
            Some(None) => continue_search = false
            Some(Some(next)) =>
              match next.value {
                None => continue_search = false
                Some(next_value) =>
                  if next_value < value {
                    current = next
                  } else {
                    continue_search = false
                  }
              }
          }
        }

        // 记录需要更新的节点
        update[i] = Some(current)
        i -= 1
      }

      // 找到待删除的节点
      let mut target : Node[A]? = None
      match current.forward.get(0) {
        Some(Some(next)) =>
          match next.value {
            Some(next_value) =>
              if next_value == value {
                target = Some(next) // 找到目标节点
              } else {

              }
            None => ()
          }
        Some(None) => ()
        None => ()
      }

      // 如果找不到待删除节点，返回false
      match target {
        None => return false
        Some(node) => {

          // 更新前向指针，跳过待删除节点
          i = 0
          while i < self.level {
            match update[i] {
              Some(update_node) =>
                match update_node.forward.get(i) {
                  Some(Some(next)) =>
                    if next == node {
                      update_node.forward[i] = node.forward[i]
                    } else {

                    }
                  _ => ()
                }
              None => ()
            }
            i += 1
          }

          // 调整跳表的层数
          let old_level = self.level
          while self.level > 1 {
            match head.forward.get(self.level - 1) {
              Some(None) => self.level -= 1
              _ => break
            }
          }
          if old_level != self.level {

          }

          // 更新跳表大小
          self.size -= 1
          return true
        }
      }
    }
  }
}

///|
/// 创建跳表迭代器
pub fn[A] iterator(self : T[A]) -> Iterator[A] {
  let first_node = match self.head {
    None => None
    Some(head) => head.forward[0]
  }
  Iterator::{ current: first_node }
}

///|
/// 获取迭代器的下一个元素
pub fn[A] next(self : Iterator[A]) -> A? {
  match self.current {
    None => None
    Some(node) => {
      // 保存当前值
      let result = node.value
      // 移动到下一个节点
      self.current = node.forward[0]
      result
    }
  }
}

///|
/// 检查迭代器是否有下一个元素
pub fn[A : Eq] has_next(self : Iterator[A]) -> Bool {
  self.current != None
}
