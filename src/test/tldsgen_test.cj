package xurls4cj.test

import std.collection.*
import std.fs.*
import std.unittest.*
import std.unittest.testmacro.*
import xurls4cj.*

@Test
public class TldsgenTest {
    @TestCase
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
    }

    @TestCase
    public func test_write_tlds() {
        let path = "./src/tlds.cj"
        let tldList = tldList()
        //writeTlds(tldList)
        @Assert(File.exists(path),true)

        let content = String.fromUtf8(File.readFrom(path))
        @Expect(content.contains("package xurls4cj"))
        //@Expect(TLDs.toString(), tldList.toString())
    }
}