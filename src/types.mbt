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

///|
/// 跳表节点结构
/// ///|
/// 跳表节点结构
pub(all) struct T[A] {
  mut head : Node[A]? // 头节点，不存储实际数据
  mut level : Int // 当前跳表的最大层数
  mut size : Int // 元素数量
} derive(Eq)

///|
pub(all) struct Node[A] {
  mut value : A? // 节点存储的值，头节点为None
  mut forward : Array[Node[A]?] // 不同层级的前向指针
} derive(Eq)

///|
pub(all) struct Iterator[A] {
  mut current : Node[A]?
}
