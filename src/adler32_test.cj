package adler

import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class adler32_test {
    @TestCase
    func testAdler32_01(): Unit {
        let testString = "Hello World"
        var result1 = 0
        result1 = Adler32.adler32_bstr(testString, 1)
        @Assert(result1, 403375133)
    }

    @TestCase
    func testAdler32_02(): Unit {
        let testString = "Hello World"
        let testBytes: Array<UInt8> = testString.toArray()
        var result2 = 0
        result2 = Adler32.adler32_buf(testBytes, 1)
        @Assert(result2, 3191698)
    }

    @TestCase
    func testAdler32_03(): Unit {
        let testString = "Hello World"
        var result3 = 0
        result3 = Adler32.adler32_str(testString, 1)
        @Assert(result3, 3191698)
    }

}