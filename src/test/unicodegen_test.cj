package xurls4cj.test

import encoding.hex.*
import std.collection.*
import std.fs.*
import std.os.*
import std.unittest.* 
import std.unittest.testmacro.*
import xurls4cj.*

@Test
public class UnicodegenTest {
    @TestCase
    public func test_remove_rune() {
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
        for (i in 0..ranges.size) {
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
    public func test_characterClassContents() {
        let ranges = ArrayList<(UInt32,UInt32)>([
            (0x0005, 0x0009),
            (0x10001, 0x10001),
            (0x1000A, 0x1000F)            
        ])
        let str = characterClassContents(ranges).toString()
        let str_exp = "\u{5}-\u{9}\u{10001}\u{1000A}-\u{1000F}"
        @Assert(str, str_exp)
    }

    @TestCase
    public func test_writeUnicode() {
        try {
            let path = currentDir().info.path.join("src").join("unicode.cj")
            let file = File(path, OpenOption.Open(true, false))

            //writeUnicode()
            let content = String.fromUtf8(File.readFrom(path))
            let allowed_ucs_char_exp = "¡-ᙿᚁ-\u{1fff}\u{200b}-‧\u{202a}-\u{202e}‰-⁞\u{2060}-\u{2fff}、-\u{d7ff}豈-﷏ﷰ-\u{ffef}𐀀-\u{0001fffd}𠀀-\u{0002fffd}𰀀-\u{0003fffd}\u{00040000}-\u{0004fffd}\u{00050000}-\u{0005fffd}\u{00060000}-\u{0006fffd}\u{00070000}-\u{0007fffd}\u{00080000}-\u{0008fffd}\u{00090000}-\u{0009fffd}\u{000a0000}-\u{000afffd}\u{000b0000}-\u{000bfffd}\u{000c0000}-\u{000cfffd}\u{000d0000}-\u{000dfffd}\u{000e1000}-\u{000efffd}"
            
            // TODO IllegalArgumentException: Invalid utf8 byte sequence.
            //let allowed_ucs_char_minus_punc_exp = "¢-¦¨-µ¸-¾À-ͽͿ-ΆΈ-ՙՠ-ֈ֊-ֿׁ-ׂׄ-ׇׅ-ײ\u{05f5}-؈؋؎-ؚ\u{061c}ؠ-٩ٮ-ۓە-ۿ\u{070e}-߶ߺ-\u{082f}\u{083f}-\u{085d}\u{085f}-ॣ०-९ॱ-ৼ৾-ੵ\u{0a77}-૯૱-\u{0c76}౸-ಃಅ-ෳ\u{0df5}-\u{0e4e}๐-๙\u{0e5c}-༃༓༕-\u{0f84}྆-࿏࿕-࿘\u{0fdb}-၉ၐ-ჺჼ-፟፩-᙭ᙯ-ᙿᚁ-ᛪᛮ-\u{1734}\u{1737}-៓ៗ៛-\u{17ff}᠆\u{180b}-\u{1943}᥆-\u{1a1d}ᨠ-\u{1a9f}ᪧ\u{1aae}-᭙᭡-᭼\u{1b7f}-\u{1bfb}ᰀ-\u{1c3a}᱀-ᱽᲀ-Ჿ\u{1cc8}-᳔᳒-\u{1fff}\u{200b}-―‘-‟\u{202a}-\u{202e}‹-›‿-⁀⁄-⁆⁒⁔\u{2060}-\u{2cf8}⳽ⴀ-ⵯ\u{2d71}-ⷿ⸂-⸅⸉-⸊⸌-⸍⸗⸚⸜-⸝⸠-⸩ⸯ⸺-⸻⹀⹂⹐-⹑⹕-\u{2fff}〄-〼\u{303e}-ヺー-ꓽꔀ-ꘌꘐ-꙲ꙴ-꙽ꙿ-꛱\u{a6f8}-ꡳ\u{a878}-\u{a8cd}꣐-ꣷꣻꣽ-꤭ꤰ-\u{a95e}ꥠ-\u{a9c0}\u{a9ce}-\u{a9dd}ꧠ-\u{aa5b}ꩠ-ꫝꫠ-ꫯꫲ-ꯪ꯬-\u{d7ff}豈-﷏ﷰ-\u{fe0f}︗-︘\u{fe1a}-︯︱-﹄﹇-﹈﹍-﹏\u{fe53}﹘-﹞﹢-\u{fe67}﹩\u{fe6c}-\u{ff00}＄（-）＋－０-９＜-＞Ａ-［］-｠｢-｣ｦ-\u{ffef}𐀀-\u{000100ff}\u{00010103}-\u{0001039e}𐎠-𐏏𐏑-\u{0001056e}𐕰-\u{00010856}𐡘-\u{0001091e}𐤠-\u{0001093e}\u{00010940}-\u{00010a4f}\u{00010a59}-𐩾𐪀-𐫯\u{00010af7}-\u{00010b38}𐭀-\u{00010b98}\u{00010b9d}-𐽔\u{00010f5a}-𐾅\u{00010f8a}-\u{1046}\u{0001104e}-𑂺\u{000110bd}𑃂-𑄿𑅄-𑅳𑅶-𑇄𑇉-𑇌𑇎-𑇚𑇜\u{000111e0}-𑈷𑈾-𑊨\u{000112aa}-𑑊𑑐-𑑙\u{0001145c}𑑞-𑓅𑓇-𑗀𑗘-𑙀𑙄-\u{0001165f}\u{0001166d}-𑚸\u{000116ba}-𑜻𑜿-𑠺\u{0001183c}-𑥃\u{00011947}-𑧡𑧣-𑨾\u{1a47}-\u{1a99}𑪝\u{00011aa3}-\u{00011aff}\u{00011b0a}-𑱀\u{00011c46}-\u{00011c6f}𑱲-𑻶\u{00011ef9}-𑽂𑽐-\u{00011ffe}𒀀-\u{0001246f}\u{00012475}-𒿰\u{00012ff3}-\u{00016a6d}𖩰-𖫴\u{00016af6}-𖬶𖬼-𖭃𖭅-𖺖\u{00016e9b}-𖿡𖿣-𛲞\u{0001bca0}-𝪆\u{0001da8c}-\u{0001e95d}\u{0001e960}-\u{0001fffd}𠀀-\u{0002fffd}𰀀-\u{0003fffd}\u{00040000}-\u{0004fffd}\u{00050000}-\u{0005fffd}\u{00060000}-\u{0006fffd}\u{00070000}-\u{0007fffd}\u{00080000}-\u{0008fffd}\u{00090000}-\u{0009fffd}\u{000a0000}-\u{000afffd}\u{000b0000}-\u{000bfffd}\u{000c0000}-\u{000cfffd}\u{000d0000}-\u{000dfffd}\u{000e1000}-\u{000efffd}"
      
            @Expect(content.contains("package xurls4cj"))
            @Expect(allowedUcsChar.size, allowed_ucs_char_exp.size)
            @Expect(allowedUcsChar, allowed_ucs_char_exp)
            //@Expect(allowedUcsCharMinusPunc.size, allowed_ucs_char_minus_punc_exp.size) 
            //@Expect(allowedUcsCharMinusPunc, allowed_ucs_char_minus_punc_exp)
        } catch (_: FSException) {
            // skip test when serving as a third-party library
        }
    }
}