package xurls4cj.test

import std.unittest.*  //测试工具
import std.unittest.testmacro.*  //测试工具
import std.fs.*
import xurls4cj.*

@Test
public class schemegenTest{
    @TestCase
    public func test_schemeList(){
        let schemeList = schemeList()
        @Assert(schemeList.size,390)
    }

    @TestCase
    public func test_writeSchemes(){
        let path = "./src/schemes.cj"
        let schemeList = schemeList()
        writeSchemes(schemeList)
        @Assert(File.exists(path),true)
    }


}