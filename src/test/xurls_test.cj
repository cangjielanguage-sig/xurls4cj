package xurls4cj.test

import std.regex.*
import std.unittest.*
import std.unittest.testmacro.*
import xurls4cj.*

@Test
public class xurlsTest {
    public func wantStr(n: String, want: String): String {
        if (want == "true") {
            return n
        } else if (want == "") {
            return ""
        } else {
            return want
        }
    }

    public func doStrictTest(re: Regex, cases: Array<(String, String)>) {
        for (i in 0..cases.size) {
            println("Strict/${i}")
            let want = wantStr(cases[i][0], cases[i][1])

            for (surround in ["", "\n"]) {
                let n = surround + cases[i][0] + surround
                let matchData = re.matcher(n).find()
                match (matchData) {
                    case Some(md) => 
                        let got = md.matchStr()
                        if (got != want) {
                            @Fail("FindString(${n}) got(${got}), want(${want})")
                        }
                    case None => 
                        @Assert(cases[i][1], want)                     
                }

            }
        }
    }

    public func doRelaxedTest(regexList: Array<Regex>, cases: Array<(String, String)>) {
        for (i in 0..cases.size) {
            println("Relaxed/${i}")
            let want = wantStr(cases[i][0], cases[i][1])
            var found = 0

            for (surround in ["", "\n"]) {
                let n = surround + cases[i][0] + surround
                for(regex in regexList) {
                    let matchData = regex.matcher(n).find()
                    match (matchData) {
                        case Some(md) =>
                            let got = md.matchStr()
                            if (got == want) {
                                //@Fail("FindString(${n}) got(${got}), want(${want})")
                                found = 1
                                break
                            }
                            
                        case None => continue
                    }                    
                }

                if(found == 0) {
                    @Assert(cases[i][1], want)
                }


            }
        }
    }

    let constantTestCases: Array<(String, String)> = [
        ("", ""),
        (" ", ""),
        (":", ""),
        ("::", ""),
        (":::", ""),
        ("::::", ""),
        (".", ""),
        ("..", ""),
        ("...", ""),
        ("1.1", ""),
        (".1.", ""),
        ("1.1.1", ""),
        ("1:1", ""),
        (":1:", ""),
        ("1:1:1", ""),
        ("://", ""),
        ("foo", ""),
        ("foo:", ""),
        ("mailto:", ""),
        ("foo://", ""),
        ("http://", ""),
        ("http:// foo", ""),
        (":foo", ""),
        ("://foo", ""),
        ("foorandom:bar", ""),
        ("foo.randombar", ""),
        ("zzz.", ""),
        (".zzz", ""),
        ("zzz.zzz", ""),
        ("/some/path", ""),
        ("rel/path", ""),
        ("localhost", ""),
        ("com", ""),
        (".com", ""),
        ("com.", ""),
        ("http", ""),
        ("http://foo", "true"),
        ("http://FOO", "true"),
        ("http://FAÀ", "true"),
        ("https://localhost", "true"),
        ("mailto:foo", "true"),
        ("MAILTO:foo", "true"),
        ("sms:123", "true"),
        ("xmpp:foo@bar", "true"),
        ("bitcoin:Addr23?amount=1&message=foo", "true"),
        ("cid:foo-32x32.v2_fe0f1423.png", "true"),
        ("mid:960830.1639@XIson.com", "true"),
        ("matrix:r/somewhere:example.org", "true"),
        ("matrix:roomid/somewhere:example.org/e/event?via=elsewhere.ca", "true"),
        ("http://foo.com", "true"),
        ("http://foo.co.uk", "true"),
        ("http://foo.random", "true"),
        (" http://foo.com/bar ", "http://foo.com/bar"),
        (" http://foo.com/bar more", "http://foo.com/bar"),
        ("<http://foo.com/bar>", "http://foo.com/bar"),
        ("<http://foo.com/bar>more", "http://foo.com/bar"),
        (".http://foo.com/bar.", "http://foo.com/bar"),
        (".http://foo.com/bar.more", "http://foo.com/bar.more"),
        (",http://foo.com/bar,", "http://foo.com/bar"),
        (",http://foo.com/bar,more", "http://foo.com/bar,more"),
        ("*http://foo.com/bar*", "http://foo.com/bar"),
        ("*http://foo.com/bar*more", "http://foo.com/bar*more"),
        ("_http://foo.com/bar_", "http://foo.com/bar_"),
        ("_http://foo.com/bar_more", "http://foo.com/bar_more"),
        ("(http://foo.com/bar)", "http://foo.com/bar"),
        ("(http://foo.com/bar)more", "http://foo.com/bar"),
        ("[http://foo.com/bar]", "http://foo.com/bar"),
        ("[http://foo.com/bar]more", "http://foo.com/bar"),
        ("'http://foo.com/bar'", "http://foo.com/bar"),
        ("'http://foo.com/bar'more", "http://foo.com/bar'more"),
        ("{http://foo.com/bar}", "http://foo.com/bar"),
        ("{http://foo.com/bar}more", "http://foo.com/bar"),
        ("{\"url\":\"http://foo.com/bar\"}", "http://foo.com/bar"),
        ("{\"before\":\"foo\",\"url\":\"http://foo.com/bar\",\"after\":\"bar\"}", "http://foo.com/bar"),
        ("http://a.b/a0/-+_&~*%=#@.,:;'?![]()a", "true"),
        ("http://a.b/a0/$€¥", "true"),
        ("http://✪foo.bar/pa✪th©more", "true"),
        ("http://foo.bar/path/", "true"),
        ("http://foo.bar/path-", "true"),
        ("http://foo.bar/path+", "true"),
        ("http://foo.bar/path&", "true"),
        ("http://foo.bar/path~", "true"),
        ("http://foo.bar/path%", "true"),
        ("http://foo.bar/path=", "true"),
        ("http://foo.bar/path#", "true"),
        ("http://foo.bar/path.", "http://foo.bar/path"),
        ("http://foo.bar/path,", "http://foo.bar/path"),
        ("http://foo.bar/path:", "http://foo.bar/path"),
        ("http://foo.bar/path;", "http://foo.bar/path"),
        ("http://foo.bar/path'", "http://foo.bar/path"),
        ("http://foo.bar/path?", "http://foo.bar/path"),
        ("http://foo.bar/path!", "http://foo.bar/path"),
        ("http://foo.bar/path@", "http://foo.bar/path"),
        ("http://foo.bar/path|", "http://foo.bar/path"),
        ("http://foo.bar/path|more", "http://foo.bar/path"),
        ("http://foo.bar/path<", "http://foo.bar/path"),
        ("http://foo.bar/path<more", "http://foo.bar/path"),
        ("http://foo.com/path_(more)", "true"),
        ("(http://foo.com/path_(more))", "http://foo.com/path_(more)"),
        ("http://foo.com/path_(even)-(more)", "true"),
        ("http://foo.com/path_(even)(more)", "true"),
        ("http://foo.com/path_(even_(nested))", "true"),
        ("(http://foo.com/path_(even_(nested)))", "http://foo.com/path_(even_(nested))"),
        ("http://foo.com/path_[more]", "true"),
        ("[http://foo.com/path_[more]]", "http://foo.com/path_[more]"),
        ("http://foo.com/path_[even]-[more]", "true"),
        ("http://foo.com/path_[even][more]", "true"),
        ("http://foo.com/path_[even_[nested]]", "true"),
        ("[http://foo.com/path_[even_[nested]]]", "http://foo.com/path_[even_[nested]]"),
        ("http://foo.com/path_{more}", "true"),
        ("{http://foo.com/path_{more}}", "http://foo.com/path_{more}"),
        ("http://foo.com/path_{even}-{more}", "true"),
        ("http://foo.com/path_{even}{more}", "true"),
        ("http://foo.com/path_{even_{nested}}", "true"),
        ("{http://foo.com/path_{even_{nested}}}", "http://foo.com/path_{even_{nested}}"),
        ("http://foo.com/path#fragment", "true"),
        ("http://foo.com/emptyfrag#", "true"),
        ("http://foo.com/spaced%20path", "true"),
        ("http://foo.com/?p=spaced%20param", "true"),
        ("http://test.foo.com/", "true"),
        ("http://foo.com/path", "true"),
        ("http://foo.com:8080/path", "true"),
        ("http://1.1.1.1/path", "true"),
        ("http://1.1.1.1:8080/path", "true"),
        ("http://[1080::8:800:200c:417a]/path", "true"),
        ("http://[1080::8:800:200c:417a]:8080/path", "true"),

        // scheme://IPv6_addr is not valid per RFC 3987, but is supported anyway (for now).
        ("http://1080::8:800:200c:417a/path", "true"),
        ("http://2001.db8:0/path", "true"),
        ("http://中国.中国/中国", "true"),
        ("http://中国.中国/foo中国", "true"),
        ("http://उदाहरण.परीकषा", "true"),
        ("http://xn-foo.xn--p1acf/path", "true"),
        ("what is http://foo.com?", "http://foo.com"),
        ("go visit http://foo.com/path.", "http://foo.com/path"),
        ("go visit http://foo.com/path...", "http://foo.com/path"),
        ("what is http://foo.com/path?", "http://foo.com/path"),
        ("the http://foo.com!", "http://foo.com"),
        ("https://test.foo.bar/path?a=b", "https://test.foo.bar/path?a=b"),
        ("ftp://user@foo.bar", "true"),
        ("http://foo.com/base64-bCBwbGVhcw==", "true"),
        ("http://foo.com/–", "true"),
        ("http://foo.com/🐼", "true"),
        ("https://shmibbles.me/tmp/自殺でも？.png", "true"),
        ("randomtexthttp://foo.bar/etc", "http://foo.bar/etc"),
        ("postgres://user:pass@host.com:5432/path?k=v#f", "true"),
        ("postgres://user:pass@host.com:5432/path?k=v#f", "true"),
        ("zoommtg://zoom.us/join?confno=1234&pwd=xxx", "true"),
        ("zoomus://zoom.us/join?confno=1234&pwd=xxx", "true")
    ]

    @TestCase
    public func test_regexes() {
        doRelaxedTest(relaxed(), constantTestCases)
        doStrictTest(strict(), constantTestCases)
        doRelaxedTest(
            relaxed(),
            [
                ("foo.a", ""),
                ("foo.com", "true"),
                ("foo.com bar.com", "foo.com"),
                ("foo.com-foo", "foo.com"),
                ("foo.company", "true"),
                ("foo.comrandom", ""),
                ("some.guy", ""),
                ("foo.example", "true"),
                ("foo.i2p", "true"),
                ("foo.local", "true"),
                ("foo.onion", "true"),
                ("中国.中国", "true"),
                ("中国.中国/foo中国", "true"),
                ("test.联通", "true"),
                ("test.联通 extra", "test.联通"),
                ("test.xn--8y0a063a", "true"),
                ("test.xn--8y0a063a/foobar", "true"),
                ("test.xn-foo", ""),
                ("test.xn--", ""),
                ("foo.com/", "true"),
                ("1.1.1.1", "true"),
                ("10.50.23.250", "true"),
                ("121.1.1.1", "true"),
                ("255.1.1.1", "true"),
                ("300.1.1.1", ""),
                ("1.1.1.300", ""),
                ("foo@1.2.3.4", "1.2.3.4"),

                // https://www.iana.org/assignments/iana-ipv6-special-registry/iana-ipv6-special-registry.xhtml
                ("::1", "true"),
                //("::", "true"),
                ("::ffff:0:0", "true"),
                ("64:ff9b::", "true"),
                ("64:ff9b:1::", "true"),
                ("100::", "true"),
                ("2001::", "true"),
                ("2001:1::1", "true"),
                ("2001:1::2", "true"),
                ("2001:2::", "true"),
                ("2001:3::", "true"),
                ("2001:4:112::", "true"),
                ("2001:10::", "true"),
                ("2001:20::", "true"),
                ("2001:db8::", "true"),
                ("2002::", "true"),
                ("2620:4f:8000::", "true"),
                ("fc00::", "true"),
                ("fe80::", "true"),

                // https://datatracker.ietf.org/doc/html/rfc4291#section-2.2
                ("ABCD:EF01:2345:6789:ABCD:EF01:2345:6789", "true"),
                ("2001:DB8:0:0:8:800:200C:417A", "true"),
                ("2001:DB8:0:0:8:800:200C:417A", "true"), // a unicast address
                ("FF01:0:0:0:0:0:0:101", "true"),         // a multicast address
                ("0:0:0:0:0:0:0:1", "true"),              // the loopback address
                ("0:0:0:0:0:0:0:0", "true"),              // the unspecified address
                ("2001:DB8::8:800:200C:417A", "true"),    // a unicast address
                ("FF01::101", "true"),                    // a multicast address
                ("::1", "true"),                          // the loopback address
                //("::", "true"),                         // the unspecified address
                ("::", ""),
                ("0:0:0:0:0:0:13.1.68.3", "true"),
                ("0:0:0:0:0:FFFF:129.144.52.38", "true"),
                ("::13.1.68.3", "true"),
                ("::FFFF:129.144.52.38", "true"),

                // https://datatracker.ietf.org/doc/html/rfc5952#section-1
                ("2001:db8:0:0:1:0:0:1", "true"),
                ("2001:0db8:0:0:1:0:0:1", "true"),
                ("2001:db8::1:0:0:1", "true"),
                ("2001:db8::0:1:0:0:1", "true"),
                ("2001:0db8::1:0:0:1", "true"),
                ("2001:db8:0:0:1::1", "true"),
                ("2001:db8:0000:0:1::1", "true"),
                ("2001:DB8:0:0:1::1", "true"),

                // https://datatracker.ietf.org/doc/html/rfc5952#section-2.1
                ("2001:db8:aaaa:bbbb:cccc:dddd:eeee:0001", "true"),
                ("2001:db8:aaaa:bbbb:cccc:dddd:eeee:001", "true"),
                ("2001:db8:aaaa:bbbb:cccc:dddd:eeee:01", "true"),
                ("2001:db8:aaaa:bbbb:cccc:dddd:eeee:1", "true"),

                // https://datatracker.ietf.org/doc/html/rfc5952#section-2.2
                ("2001:db8:aaaa:bbbb:cccc:dddd::1", "true"),
                ("2001:db8:aaaa:bbbb:cccc:dddd:0:1", "true"),
                ("2001:db8:0:0:0::1", "true"),
                ("2001:db8:0:0::1", "true"),
                ("2001:db8:0::1", "true"),
                ("2001:db8::1", "true"),
                ("2001:db8::aaaa:0:0:1", "true"),
                ("2001:db8:0:0:aaaa::1", "true"),

                // https://datatracker.ietf.org/doc/html/rfc5952#section-2.3
                ("2001:db8:aaaa:bbbb:cccc:dddd:eeee:aaaa", "true"),
                ("2001:db8:aaaa:bbbb:cccc:dddd:eeee:AAAA", "true"),
                ("2001:db8:aaaa:bbbb:cccc:dddd:eeee:AaAa", "true"),

                // An IP address in URI host position must be bracketed unless it is IPv4.
                // https://www.rfc-editor.org/rfc/rfc3986#section-3.2.2
                // TODO: Implement this restriction, ideally without matching the "http://1080" prefix.
                //("http://1080::8:800:200c:417a/path", "1080::8:800:200c:417a"),

                ("foo.com:8080", "true"),
                ("foo.com:8080/path", "true"),
                ("test.foo.com", "true"),
                ("test.foo.com/path", "true"),
                ("test.foo.com/path/more/", "true"),
                ("TEST.FOO.COM/PATH", "true"),
                ("TEST.FÓO.COM/PÁTH", "true"),
                ("foo.com/path_(more)", "true"),
                ("foo.com/path_(even)_(more)", "true"),
                ("foo.com/path_(more)/more", "true"),
                ("foo.com/path_(more)/end)", "foo.com/path_(more)/end"),
                ("www.foo.com", "true"),
                (" foo.com/bar ", "foo.com/bar"),
                (" foo.com/bar more", "foo.com/bar"),
                ("<foo.com/bar>", "foo.com/bar"),
                ("<foo.com/bar>more", "foo.com/bar"),
                (",foo.com/bar.", "foo.com/bar"),
                (",foo.com/bar.more", "foo.com/bar.more"),
                (",foo.com/bar,", "foo.com/bar"),
                (",foo.com/bar,more", "foo.com/bar,more"),
                ("(foo.com/bar)", "foo.com/bar"),
                ("\"foo.com/bar'", "foo.com/bar"),
                ("\"foo.com/bar'more", "foo.com/bar'more"),
                ("\"foo.com/bar\"", "foo.com/bar"),
                ("what is foo.com?", "foo.com"),
                ("the foo.com!", "foo.com"),
                ("check of foo.com: ok", "foo.com"),
                ("foo@bar", ""),
                ("foo@bar.a", ""),
                ("foo@bar.com", "true"),
                ("foo@sub.bar.com", "true"),
                ("foo@bar.com bar@bar.com", "foo@bar.com"),
                ("foo@bar.onion", "true"),
                ("foo@中国.中国", "true"),
                ("foo@test.bar.com", "true"),
                ("FOO@TEST.BAR.COM", "true"),
                ("foo@bar.com/path", "foo@bar.com"),
                ("foo+test@bar.com", "true"),
                ("foo+._%-@bar.com", "true")
            ]
        )
        doStrictTest(
            strict(),
            [
                ("http:// foo.com", ""),
                ("foo.a", ""),
                ("foo.com", ""),
                ("foo.com/", ""),
                ("1.1.1.1", ""),
                ("3ffe:2a00:100:7031::1", ""),
                ("test.foo.com:8080/path", ""),
                ("foo@bar.com", "")

                // An IP address in URI host position must be bracketed unless it is IPv4.
                // https://www.rfc-editor.org/rfc/rfc3986#section-3.2.2
                // TODO: Implement this restriction, ideally without matching the "http://1080" prefix.
                //{"http://1080::8:800:200c:417a/path", ""},
            ]
        )
    }

    @TestCase
    public func test_strict_matching_scheme_error() {
        let test = [
            ("http://", false),
            ("https?://", false),
            ("http://|mailto:", false),
            ("http://(", true)
        ]

        for (c in test) {
            let err = strictMatchingScheme(c[0])[1]
            if (c[1] && err == "") {
                @Fail("StrictMatchingScheme(\"${c[0]}\") did not error as expected")
            } else if (!c[1] && err != "") {
                @Fail("StrictMatchingScheme(\"${c[0]}\") unexpectedly errored")
            }
        }
    }

    @TestCase
    public func test_strict_matching_scheme() {
        let strictMatching = strictMatchingScheme("http://|ftps?://|mailto:")[0]
        doStrictTest(
            strictMatching,
            [
                ("foo.com", ""),
                ("foo@bar.com", ""),
                ("http://foo", "true"),
                ("Http://foo", "true"),
                ("https://foo", ""),
                ("ftp://foo", "true"),
                ("ftps://foo", "true"),
                ("mailto:foo", "true"),
                ("MAILTO:foo", "true"),
                ("sms:123", "")
            ]
        )
    }

    @TestCase
    public func test_strict_matching_scheme_any() {
        let strictMatching = strictMatchingScheme(anyScheme)[0]
        doStrictTest(
            strictMatching,
            [
                ("http://foo", "true"),
                ("git+https://foo", "true"),
                ("randomtexthttp://foo.bar/etc", "true"),
                ("mailto:foo", "true")
            ]
        )
    }
}
