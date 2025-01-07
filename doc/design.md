# Adler32 校验和算法设计文档

## 描述
Adler32 是一种校验和算法，它比 CRC32 计算速度快，但可靠性稍差。该模块提供了计算二进制字符串、字节数组和 UTF-8 字符串的 Adler32 校验和功能。

## Adler32 类设计 API

### 类描述
Adler32 类提供了静态方法来计算不同类型数据的 Adler32 校验和。算法使用两个累加器 a 和 b，其中 a 是字节值的简单和，b 是所有 a 值的和。最终的校验和将 b 值左移 16 位与 a 值组合而成。

### 类API
```cangjie
public class Adler32 {
    // 当前版本号
    public static let version: String

    // 计算二进制字符串的 Adler32 校验和
    public static func adler32_bstr(bstr: String, seed: Int64): Int64

    // 计算字节数组的 Adler32 校验和
    public static func adler32_buf(buf: Array<UInt8>, seed: Int64): Int64

    // 计算UTF-8字符串的 Adler32 校验和
    public static func adler32_str(str: String, seed: Int64): Int64
}
```

## 架构图

### 依赖关系

```
+----------------+
|    Adler32     |
+----------------+
         |
         v
+----------------+
|    std.math    |
+----------------+
```

### 架构图设计描述
```cangjie
// Adler32 模块设计原理
1. 模块只依赖标准库的 math 包
2. 所有方法都是静态方法，无需实例化
3. 支持自定义种子值进行校验和计算
4. 针对不同数据类型（二进制字符串、字节数组、UTF-8字符串）提供专门的处理方法
5. 使用分块处理来优化大数据的性能
```

## 展示示例

```cangjie
// 计算字符串的 Adler32 校验和
import adler32.Adler32

func main() {
    let str = "Hello, World!"
    let checksum = Adler32.adler32_str(str, -1)
    println("Adler32 checksum: ${checksum}")
}
```

```cangjie
// 使用自定义种子值计算字节数组的校验和
import adler32.Adler32

func main() {
    let data = [0x48_u8, 0x65_u8, 0x6C_u8, 0x6C_u8, 0x6F_u8]
    let seed = 1
    let checksum = Adler32.adler32_buf(data, seed)
    println("Adler32 checksum with seed: ${checksum}")
}
```