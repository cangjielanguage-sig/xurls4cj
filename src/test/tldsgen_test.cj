package xurls4cj.test

import std.collection.*
import std.fs.*
import std.os.*
import std.unittest.*
import std.unittest.testmacro.*
import xurls4cj.*
import xurls4cj.tool.*

@Test
public class TldsgenTest {
    /*@TestCase
    public func test_clean_tld() {
        @Expect(cleanTLD("ASDF"), "asdf")
        @Expect(cleanTLD("aSdF"), "asdf")
        @Expect(cleanTLD("XN--asdf"), "")
        @Expect(cleanTLD("xn--aSdf"), "")
        @Expect(cleanTLD("Xn--Asdf"), "")
        @Expect(cleanTLD("Xn-Asdf"),  "xn-asdf")

    }

    @TestCase
    public func test_tld_list() {
        let tldList = tldList()
        @Expect(tldList.size, 1454)
        @Expect(tldList.contains("aaa"), true)
        @Expect(tldList.contains("xn--"), false)
        @Expect(tldList.contains("com"), true)
        @Expect(tldList.contains("中国"), true)
        @Expect(tldList.contains("한국"), true)
        @Expect(tldList.contains("みんな"), true)
        @Expect(tldList.contains("कॉम"), true)
        @Expect(tldList.contains("الاردن"), true)
        @Expect(tldList.contains("католик"), true)
    }
*/
    @TestCase
    public func test_tld_file() {
        let path = getRootPath(Path("src").join("tlds.cj").toString(), module: "xurls4cj")
        let content = String.fromUtf8(File.readFrom(path))
        @Expect(content.contains("package xurls4cj"))

        //for (i in 0..tldList.size) {
        //    @Expect(TLDs[i], tldList[i])
        //}
    }
}
