# Adler32 API 文档

## 类
### Adler32
Adler32 校验和算法的实现类。

#### 静态字段
```
/**
 * 当前版本号
 */
public static let version: String
```

#### 静态方法
```
/**
 * 计算二进制字符串的 Adler32 校验和
 * @param bstr 要计算校验和的二进制字符串
 * @param seed 初始种子值，如果为-1则使用默认种子(1)
 * @return 计算得到的 Adler32 校验和
 */
public static func adler32_bstr(bstr: String, seed: Int64): Int64
```

```
/**
 * 计算字节数组的 Adler32 校验和
 * @param buf 要计算校验和的字节数组
 * @param seed 初始种子值，如果为-1则使用默认种子(1)
 * @return 计算得到的 Adler32 校验和
 */
public static func adler32_buf(buf: Array<UInt8>, seed: Int64): Int64
```

```
/**
 * 计算 UTF-8 字符串的 Adler32 校验和
 * 该方法会正确处理 UTF-8 编码的字符，包括:
 * - ASCII 字符 (0-127)
 * - 双字节字符 (128-2047)
 * - 三字节字符 (2048-65535，不含代理对范围)
 * - 四字节字符 (包含代理对，Unicode 扩展平面字符)
 * 
 * @param str 要计算校验和的 UTF-8 字符串
 * @param seed 初始种子值，如果为-1则使用默认种子(1)
 * @return 计算得到的 Adler32 校验和
 */
public static func adler32_str(str: String, seed: Int64): Int64
```

### 返回值说明
所有方法返回的校验和都是一个 64 位整数，其中：
- 高 16 位是 b 的值
- 低 16 位是 a 的值
- 计算公式: `(b << 16) | a`

### 种子值说明
- 当 seed 为 -1 时，使用默认种子值 1
- 当 seed 不为 -1 时：
  - a 初始化为 `seed & 65535`
  - b 初始化为 `(seed >> 16) & 65535`

### 使用示例
```cangjie
import adler32.*

func main() {
    // 计算字符串校验和
    let str = "Hello, World!"
    let checksum1 = Adler32.adler32_str(str, -1)
    
    // 计算字节数组校验和
    let bytes = [0x48_u8, 0x65_u8, 0x6C_u8, 0x6C_u8, 0x6F_u8]
    let checksum2 = Adler32.adler32_buf(bytes, -1)
    
    // 使用自定义种子值
    let checksum3 = Adler32.adler32_str(str, 12345)
}
```