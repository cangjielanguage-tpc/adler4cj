/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package adler32

import std.math.*

/**
 * Adler32 校验和算法的实现类
 */
public class Adler32 {
    /** 当前版本号，与 cjpm.toml 中 package.version 保持一致 */
    public static let version = "1.0.1"

    private static func ushr(value: Int64, shift: Int64): Int64 {
        return value >> shift
    }

    private static func shr(value: Int64, shift: Int64): Int64 {
        return value >> shift
    }

    private static func shl(value: Int64, shift: Int64): Int64 {
        return value << shift
    }

    /**
     * 计算二进制字符串的 Adler32 校验和
     * @param bstr 要计算校验和的二进制字符串
     * @param seed 初始种子值，如果为-1则使用默认种子
     * @return 计算得到的 Adler32 校验和
     */
    public static func adler32_bstr(bstr: String, seed: Int64): Int64 {
        var a = 1
        var b = 0
        let L = bstr.size
        var M = 0
        if (seed != -1) {
            a = seed & 65535
            b = ushr(seed, 16)
        }
        var i = 0
        while (i < L) {
            M = min(L - i, 2654) + i
            while (i < M) {
                a += Int64(UInt32(Rune(bstr[i])) & 255)
                b += a
                i++
            }
            a = (15 * (ushr(a, 16)) + (a & 65535))
            b = (15 * (ushr(b, 16)) + (b & 65535))
        }
        return (shl((b % 65521), 16)) | (a % 65521)
    }

    /**
     * 计算字节数组的 Adler32 校验和
     * @param buf 要计算校验和的字节数组
     * @param seed 初始种子值，如果为-1则使用默认种子
     * @return 计算得到的 Adler32 校验和
     */
    public static func adler32_buf(buf: Array<UInt8>, seed: Int64): Int64 {
        var a = 1
        var b = 0
        let L = buf.size
        var M = 0
        if (seed != -1) {
            a = seed & 65535
            b = (ushr(seed, 16)) & 65535
        }
        var i = 0
        while (i < L) {
            M = min(L - i, 2654) + i
            while (i < M) {
                a += Int64(buf[i] & 255)
                b += a
                i++
            }
            a = (15 * (ushr(a, 16)) + (a & 65535))
            b = (15 * (ushr(b, 16)) + (b & 65535))
        }
        return (shl((b % 65521), 16)) | (a % 65521)
    }

    /**
     * 计算UTF-8字符串的 Adler32 校验和
     * @param str 要计算校验和的UTF-8字符串
     * @param seed 初始种子值，如果为-1则使用默认种子
     * @return 计算得到的 Adler32 校验和
     */
    public static func adler32_str(str: String, seed: Int64): Int64 {
        var a = 1
        var b = 0
        let L = str.size
        var M = 0
        var c = 0
        var d = 0
        if (seed != -1) {
            a = seed & 65535
            b = ushr(seed, 16)
        }
        var i = 0
        while (i < L) {
            M = min(L - i, 2918)
            while (M > 0) {
                c = Int64(UInt32(Rune(str[match (0) {
                        case _ =>
                            i++;
                            i - 1
                    }])))
                if (c < 128) {
                    a += c
                } else if (c < 2048) {
                    a += 192 | ((shr(c, 6)) & 31)
                    b += a
                    M--
                    a += 128 | (c & 63)
                } else if (c >= 55296 && c < 57344) {
                    c = (c & 1023) + 64
                    d = Int64(UInt32(Rune(str[match (0) {
                            case _ =>
                                i++;
                                i - 1
                        }]))) & 1023
                    a += 240 | ((shr(c, 8)) & 7)
                    b += a
                    M--
                    a += 128 | ((shr(c, 2)) & 63)
                    b += a
                    M--
                    a += 128 | ((shr(d, 6)) & 15) | (shl((c & 3), 4))
                    b += a
                    M--
                    a += 128 | (d & 63)
                } else {
                    a += 224 | ((shr(c, 12)) & 15)
                    b += a
                    M--
                    a += 128 | ((shr(c, 6)) & 63)
                    b += a
                    M--
                    a += 128 | (c & 63)
                }
                b += a
                M--
            }
            a = (15 * (ushr(a, 16)) + (a & 65535))
            b = (15 * (ushr(b, 16)) + (b & 65535))
        }
        return (shl((b % 65521), 16)) | (a % 65521)
    }
}
