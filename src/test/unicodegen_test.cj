package xurls4cj.test

import std.collection.*
import encoding.hex.*
import std.unittest.* 
import std.unittest.testmacro.*
import std.fs.*
import xurls4cj.*

@Test
public class unicodegenTest{
    @TestCase
    public func test_removeRune(){
        let ranges = ArrayList<(UInt32,UInt32)>([
            (0x00005, 0x00009),
            (0x0000C, 0x0000C),
            (0xA0000, 0xAAAAA)            
        ])

        let ranges_less_than_min = ranges.clone()
        let ranges_more_than_max = ranges.clone()
        let ranges_not_in = ranges.clone()
        let ranges_equal_same = ranges.clone()
        let ranges_equal_left = ranges.clone()
        let ranges_equal_right = ranges.clone()
        let ranges_in = ranges.clone()


        removeRune(ranges_less_than_min, 0x00003)
        removeRune(ranges_more_than_max, 0xAAABB)
        removeRune(ranges_not_in, 0x0000A)
        removeRune(ranges_equal_same, 0x0000C)
        removeRune(ranges_equal_left, 0x00005)
        removeRune(ranges_equal_right, 0x00009)
        removeRune(ranges_in, 0xA0009)

        @Expect(ranges_less_than_min.size, 3)
        @Expect(ranges_more_than_max.size, 3)
        @Expect(ranges_not_in.size, 3)
        for(i in 0..ranges.size){
            @Expect(ranges_less_than_min[i][0], ranges[i][0])
            @Expect(ranges_less_than_min[i][1], ranges[i][1])

            @Expect(ranges_more_than_max[i][0], ranges[i][0])
            @Expect(ranges_more_than_max[i][1], ranges[i][1])
            
            @Expect(ranges_not_in[i][0], ranges[i][0])
            @Expect(ranges_not_in[i][1], ranges[i][1])

        }

        @Expect(ranges_equal_same.size, 2)
        @Expect(ranges_equal_same[0][0], ranges[0][0])
        @Expect(ranges_equal_same[0][1], ranges[0][1])
        @Expect(ranges_equal_same[1][0], ranges[2][0])
        @Expect(ranges_equal_same[1][1], ranges[2][1])

        @Expect(ranges_equal_left.size, 3)
        @Expect(ranges_equal_left[0][0], 0x0006)
        @Expect(ranges_equal_left[0][1], ranges[0][1])
        @Expect(ranges_equal_left[1][0], ranges[1][0])
        @Expect(ranges_equal_left[1][1], ranges[1][1])
        @Expect(ranges_equal_left[2][0], ranges[2][0])
        @Expect(ranges_equal_left[2][1], ranges[2][1])


        @Expect(ranges_equal_right.size, 3)
        @Expect(ranges_equal_right[0][0], ranges[0][0])
        @Expect(ranges_equal_right[0][1],0x0008)
        @Expect(ranges_equal_right[1][0], ranges[1][0])
        @Expect(ranges_equal_right[1][1], ranges[1][1])
        @Expect(ranges_equal_right[2][0], ranges[2][0])
        @Expect(ranges_equal_right[2][1], ranges[2][1])

        @Expect(ranges_in.size, 4)
        @Expect(ranges_in[0][0], ranges[0][0])
        @Expect(ranges_in[0][1], ranges[0][1])
        @Expect(ranges_in[1][0], ranges[1][0])
        @Expect(ranges_in[1][1], ranges[1][1])
        @Expect(ranges_in[2][0], ranges[2][0])
        @Expect(ranges_in[2][1], 0xA0008)
        @Expect(ranges_in[3][0], 0xA000A)
        @Expect(ranges_in[3][1], ranges[2][1])


    }

    @TestCase
    public func test_characterClassContents(){
        let ranges = ArrayList<(UInt32,UInt32)>([
            (0x0005, 0x0009),
            (0x10001, 0x10001),
            (0xA0000, 0xAAAAA)            
        ])
        let str = characterClassContents(ranges)
        let str_exp = "\\u{5}-\\u{9}\\u{65537}\\u{655360}-\\u{699050}"
        @Assert(str, str_exp)
    }

    @TestCase
    public func test_writeUnicode(){
        let path = "./src/unicode.cj"
        writeUnicode()
        @Assert(File.exists(path),true)
        
        let content = String.fromUtf8(File.readFrom(path))
        @Assert(content.contains("package xurls4cj"))
        @Assert(content.contains("-"))

    }
}