/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package adler32

import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class adler32_test {
    /**
     * 测试二进制字符串的 Adler32 计算
     */
    @TestCase
    func testAdler32Bstr(): Unit {
        // 基本测试
        let testString = "Hello World"
        var result = Adler32.adler32_bstr(testString, 1)
        @Assert(result, 403375133)

        // 空字符串测试
        result = Adler32.adler32_bstr("", -1)
        @Assert(result, 1)
    }

    /**
     * 测试字节数组的 Adler32 计算
     */
    @TestCase
    func testAdler32Buf(): Unit {
        // 基本测试
        let testString = "Hello World"
        let testBytes: Array<UInt8> = testString.toArray()
        var result = Adler32.adler32_buf(testBytes, 1)
        @Assert(result, 403375133)

        // 空数组测试
        let emptyBytes: Array<UInt8> = []
        result = Adler32.adler32_buf(emptyBytes, -1)
        @Assert(result, 1)

        // 特殊字节测试
        let specialBytes: Array<UInt8> = [0xFF_u8, 0x00_u8, 0x7F_u8]
        result = Adler32.adler32_buf(specialBytes, -1)
        @Assert(result != 1)
    }

    /**
     * 测试 UTF-8 字符串的 Adler32 计算
     */
    @TestCase
    func testAdler32Str(): Unit {
        // ASCII 字符串测试
        let asciiStr = "Hello World"
        var result = Adler32.adler32_str(asciiStr, 1)
        @Assert(result, 403375133)

        // 空字符串测试
        result = Adler32.adler32_str("", -1)
        @Assert(result, 1)

        // Unicode 字符串测试
        let unicodeStr = "Hello, 世界! 🌍"
        result = Adler32.adler32_str(unicodeStr, -1)
        @Assert(result != 1)

        // 长字符串测试
        let longStr = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
        result = Adler32.adler32_str(longStr, 1)
        @Assert(result, 963915905)
    }

    /**
     * 测试 UTF-8 字符串的各种编码情况
     */
    @TestCase
    func testUtf8Encoding(): Unit {
        // 1. 测试单字节 ASCII 字符 (c < 128)
        let ascii = "Hello"
        var result = Adler32.adler32_str(ascii, -1)
        @Assert(result != 1)

        // 2. 测试双字节 UTF-8 字符 (128 <= c < 2048)
        let twoBytes = "привет" // 俄语
        result = Adler32.adler32_str(twoBytes, -1)
        @Assert(result != 1)

        // 3. 测试三字节 UTF-8 字符 (2048 <= c < 55296 或 57344 <= c < 65536)
        let threeBytes = "你好世界" // 中文
        result = Adler32.adler32_str(threeBytes, -1)
        @Assert(result != 1)

        // 4. 测试四字节 UTF-8 字符 (代理对范围: 55296 <= c < 57344)
        let surrogatePairs = "🌍🌎🌏" // Emoji 地球
        result = Adler32.adler32_str(surrogatePairs, -1)
        @Assert(result != 1)

        // 5. 测试混合编码
        let mixed = "Hello 你好 🌍 привет"
        result = Adler32.adler32_str(mixed, -1)
        @Assert(result != 1)
    }

    /**
     * 测试边界条件下的 UTF-8 编码
     */
    @TestCase
    func testUtf8EdgeCases(): Unit {
        // 1. 测试 2048 边界值附近的字符
        let near2048 = "ۿ\u{0800}ځ"
        var result = Adler32.adler32_str(near2048, -1)
        @Assert(result != 1)

        // 2. 测试代理区两侧的边界值
        // 注：\u{D800}~\u{DFFF} 不是合法的 Unicode 标量值，无法出现在仓颉字符串中，
        // 这里测试代理区两侧最近的有效码点
        let nearSurrogate = "\u{D7FF}\u{E000}"
        result = Adler32.adler32_str(nearSurrogate, -1)
        @Assert(result != 1)

        // 3. 测试最大 Unicode 码点附近的字符
        let maxUnicode = "\u{FFFE}\u{FFFF}"
        result = Adler32.adler32_str(maxUnicode, -1)
        @Assert(result != 1)
    }

    /**
     * 测试不同长度的字符串
     */
    @TestCase
    func testVaryingLengths(): Unit {
        // 1. 测试单个字符
        let single = "世"
        var result = Adler32.adler32_str(single, -1)
        @Assert(result != 1)

        // 2. 测试中等长度的混合字符串
        let medium = "Hello世界🌍Hello世界🌍Hello世界🌍Hello世界🌍Hello世界🌍Hello世界🌍Hello世界🌍Hello世界🌍Hello世界🌍Hello世界🌍Hello世界🌍"
        result = Adler32.adler32_str(medium, -1)
        @Assert(result != 1)

        // 3. 测试包含多个代理对的字符串
        let multiSurrogate = "🌍🌎🌏🌍🌎🌏🌍🌎🌏🌍🌎🌏🌍🌎🌏🌍🌎🌏🌍🌎🌏🌍🌎🌏"
        result = Adler32.adler32_str(multiSurrogate, -1)
        @Assert(result != 1)
    }

    /**
     * 测试混合字符串场景
     */
    @TestCase
    func testMixedString(): Unit {
        // 混合 ASCII、双字节、三字节和四字节字符
        let mixed = "Hello世界🌍¢"
        var result = Adler32.adler32_str(mixed, -1)
        @Assert(result != 1)

        // 特殊字符序列
        let special = "Hello\u{0080}\u{07FF}\u{FFFF}" // 边界 Unicode 字符
        result = Adler32.adler32_str(special, -1)
        @Assert(result != 1)
    }

    /**
     * 测试数据一致性
     */
    @TestCase
    func testDataConsistency(): Unit {
        // 相同内容不同编码方式的一致性
        let str = "Hello"
        let bytes = str.toArray()

        let strResult = Adler32.adler32_str(str, 1)
        let bstrResult = Adler32.adler32_bstr(str, 1)
        let bufResult = Adler32.adler32_buf(bytes, 1)

        @Assert(strResult == bstrResult)
        @Assert(strResult == bufResult)
    }

    /**
     * 测试代理对字符的处理
     */
    @TestCase
    func testSurrogatePairs(): Unit {
        // 1. 测试单个代理对
        let singlePair = "𐐷" // U+10437, 编码为 \uD801\uDC37
        var result = Adler32.adler32_str(singlePair, -1)
        @Assert(result != 1)

        // 2. 测试增补平面字符（UTF-16 中需用代理对表示，仓颉字符串中为单个码点）
        // 包含 UTF-16 中最小代理对 D800 DC00、代理对 D801 DC37、最大代理对 DBFF DFFF 对应的码点
        let surrogatePairs = "\u{10000}\u{10437}\u{10FFFF}"
        result = Adler32.adler32_str(surrogatePairs, -1)
        @Assert(result != 1)

        // 3. 测试混合增补平面字符和普通字符
        let mixedPairs = "A\u{10437}B" // ASCII + 增补平面字符 + ASCII
        result = Adler32.adler32_str(mixedPairs, -1)
        @Assert(result != 1)

        // 4. 测试连续的增补平面字符
        let consecutivePairs = "\u{10437}\u{10438}\u{10439}"
        result = Adler32.adler32_str(consecutivePairs, -1)
        @Assert(result != 1)

        // 5. 测试增补平面字符的边界码点
        // 注：单独的代理项（D800~DFFF）不是合法 Unicode 标量值，
        // 这里测试增补平面的最小/最大码点
        let edgeCases = "\u{10000}\u{10FFFF}"
        
        result = Adler32.adler32_str(edgeCases, -1)
        @Assert(result != 1)

        // 6. 测试代理对的 UTF-8 编码转换
        // 代理对会被编码为 4 字节的 UTF-8 序列
        let utf8Sequence = "𝄞" // 音符符号，使用代理对表示
        result = Adler32.adler32_str(utf8Sequence, -1)
        @Assert(result != 1)
    }
}
