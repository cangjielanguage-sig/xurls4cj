package xurls4cj

import std.collection.*
import std.regex.*
import std.sync.*

// pathCont 基于 https://www.rfc-editor.org/rfc/rfc3987#section-2.2
const unreservedChar = "a-zA-Z0-9\\-._~" // 非保留字符
const endUnreservedChar = "a-zA-Z0-9\\-_~" // 允许出现在路径末尾的非保留字符
const midSubDelimChar = "!$&'*+,;=" // 允许出现在路径中的分隔符字符
const endSubDelimChar = "$&+=" // 允许出现在路径中的分隔符字符
const midIPathSegmentChar = unreservedChar + "%" + midSubDelimChar + ":@" + allowedUcsChar // 路径段中间允许的字符
const endIPathSegmentChar = endUnreservedChar + "%" + endSubDelimChar + allowedUcsCharMinusPunc // 路径段末尾允许的字符
const iPrivateChar = "\u{E000}-\u{F8FF}\u{F0000}-\u{FFFFD}\u{100000}-\u{10FFFD}" // 私有字符集
const midIChar = "/?#\\\\" + midIPathSegmentChar + iPrivateChar // 路径中间的有效字符
const endIChar = "/#" + endIPathSegmentChar + iPrivateChar // 路径末尾的有效字符
const wellParen = "\\((?:[" + midIChar + "]|\\([" + midIChar + "]*\\))*\\)"
const wellBrack = "\\[(?:[" + midIChar + "]|\\[[" + midIChar + "]*\\])*\\]"
const wellBrace = "\\{(?:[" + midIChar + "]|\\{[" + midIChar + "]*\\})*\\}"
const wellAll = wellParen + "|" + wellBrack + "|" + wellBrace
const pathCont = "(?:[" + midIChar + "]*(?:" + wellAll + "|[" + endIChar + "]))+" // 路径的主要匹配规则

const letter = "a-zA-Zà-öø-ÿĀ-žΑ-ωА-я一-龥ぁ-ゔァ-ヴー々〆〤ก-๙ᄀ-ᇿ" // 支持的字母字符
const mark = "-ͯ‿⁀" // 标记字符
const number = "\\d" // 数字
const iriChar = letter + mark + number // 用于 IRI（国际化资源标识符）
const iri = "[" + iriChar + "](?:[" + iriChar + "\\-]*[" + iriChar + "])?"
const subdomain = "(?:" + iri + "\\.)+" // 定义子域名的正则表达式
const octet = "(?:25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9][0-9]|[0-9])" // 定义子网段的正则表达式
const ipv4Addr = octet + "\\." + octet + "\\." + octet + "\\." + octet // 定义 IPv4 地址的正则表达式

// 定义 IPv6 地址的正则表达式
const h4 = "[0-9a-fA-F]{1,4}"
const ipv6AddrMinusEmpty = "(?:" +
    // 7 colon-terminated chomps, followed by a final chomp or the rest of an elision.
    "(?:" + h4 + ":){7}(?:" + h4 + "|:)|" +
    // 6 chomps, followed by an IPv4 address or elision with final chomp or final elision.
    "(?:" + h4 + ":){6}(?:" + ipv4Addr + "|:" + h4 +
    "|:)|" +
        // 5 chomps, followed by an elision with optional IPv4 or up to 2 final chomps.
        "(?:" + h4 + ":){5}(?::" + ipv4Addr + "|(?::" + h4 + "){1,2}|:)|" +
        // 4 chomps, followed by an elision with optional IPv4 (optionally preceded by a chomp) or
        // up to 3 final chomps.
        "(?:" + h4 + ":){4}(?:(?::" + h4 +
    "){0,1}:" + ipv4Addr + "|(?::" + h4 + "){1,3}|:)|" +
        // 3 chomps, followed by an elision with optional IPv4 (preceded by up to 2 chomps) or
        // up to 4 final chomps.
        "(?:" + h4 + ":){3}(?:(?::" + h4 + "){0,2}:" + ipv4Addr +
    "|(?::" + h4 + "){1,4}|:)|" +
        // 2 chomps, followed by an elision with optional IPv4 (preceded by up to 3 chomps) or
        // up to 5 final chomps.
        "(?:" + h4 + ":){2}(?:(?::" + h4 + "){0,3}:" + ipv4Addr + "|(?::" + h4 + "){1,5}|:)|" +
    // 1 chomp, followed by an elision with optional IPv4 (preceded by up to 4 chomps) or
    // up to 6 final chomps.
    "(?:" + h4 + ":){1}(?:(?::" + h4 + "){0,4}:" + ipv4Addr + "|(?::" + h4 + "){1,6}|:)|" +
        // elision, followed by optional IPv4 (preceded by up to 5 chomps) or
        // up to 7 final chomps.
        // ":" is an intentionally omitted alternative, to avoid matching "::".
        ":(?:(?::" + h4 + "){0,5}:" +
    ipv4Addr + "|(?::" + h4 + "){1,7})" + ")"
const ipv6Addr = "(?:" + ipv6AddrMinusEmpty + "|::)"
const ipAddrMinusEmpty = "(?:" + ipv6AddrMinusEmpty + "|\\b" + ipv4Addr + "\\b)" 
const port = "(?::[0-9]+)?" // 端口号

// 定义一些常见的 URL schemes
let schemesNoAuthority = [
    "bitcoin", // Bitcoin
    "cid", // Content-ID
    "file", // Files
    "geo", // Geographic location
    "magnet", // Torrent magnets
    "mailto", // Mail
    "matrix", // Matrix
    "mid", // Message-ID
    "sms", // SMS
    "tel", // Telephone
    "xmpp" // XMPP
]

// 尚未正式注册的知名 URL schemes
// 源自 https://en.wikipedia.org/wiki/List_of_URI_schemes#Unofficial_but_common_URI_schemes.
let schemesUnofficial = [
    "gemini", // gemini
    "jdbc", // Java database Connectivity
    "moz-extension", // Firefox extension
    "postgres", // PostgreSQL (short form)
    "postgresql", // PostgreSQL
    "slack", // Slack
    "zoommtg", // Zoom (desktop)
    "zoomus" // Zoom (mobile) 
]

// AnyScheme 传递给 StrictMatchingScheme 来匹配任何可能有效的 scheme
let anyScheme = "(?:[a-zA-Z][a-zA-Z.\\-+]*://|" + anyOf(schemesNoAuthority) + ":)"

func anyOf(arr: Array<String>): String {
    let b = StringBuilder()
    b.append("(?:")

    for (i in 0..arr.size) {
        if (i != 0) {
            b.append("|")
        }
        b.append(arr[i])
    }
    b.append(")")

    return b.toString()
}

// 严格匹配 URL 的正则表达式
func strictExp(): String {
    let schemes = "(?:(?i)(?:" + anyOf(schemes) + "|" + anyOf(schemesUnofficial) + ")://|" + anyOf(schemesNoAuthority) +
        ":)"
    return schemes + pathCont
}

// 宽松匹配 URL 的正则表达式
func relaxedExp(): Array<Regex> {
    var asciiTLDs: Array<String> = []
    var unicodeTLDs: Array<String> = []

    for (i in 0..TLDs.size) {
        if (TLDs[i][0] >= 128) {
            asciiTLDs = TLDs[0..i]
            unicodeTLDs = TLDs[(i + 1)..TLDs.size]
            break
        }
    }

    let asciiAndPseudoTLDsSize = asciiTLDs.size + pseudoTLDs.size
    let asciiAndPseudoTLDs = Array<String>(asciiAndPseudoTLDsSize) { _ => ""}
    asciiAndPseudoTLDs[0..asciiTLDs.size] = asciiTLDs
    asciiAndPseudoTLDs[asciiTLDs.size..(asciiTLDs.size + pseudoTLDs.size)] = pseudoTLDs

    let punycode = "xn--[a-z0-9-]+"
    let tlds = "(?:(?i)" + punycode + "|" + anyOf(asciiAndPseudoTLDs) + "\\b|" + anyOf(unicodeTLDs) + ")"
    let domain = subdomain + tlds

    let hostName = "(?:" + domain + "|\\[" + ipv6Addr + "\\]|\\b" + ipv4Addr + "\\b)"
    let webURL = hostName + port + "(?:/" + pathCont + "|/)?"
    let email = "(?:[a-zA-Z0-9._%\\-+]+@" + domain + ")"

    // 由于字符串长度超出了正则引擎限制，以数组形式分别保存
    let regexStrict = Regex(strictExp())
    let regexIPv6 = Regex(ipv6AddrMinusEmpty)
    let regexEmail = Regex(email)
    let regexWebURL = Regex(webURL)
 
    return Array<Regex>([regexStrict, regexIPv6, regexEmail, regexWebURL])
}

public class Xurls {

    public init() {}

    // 严格匹配 URL
    public func strict(text: String): String {
        let md = Regex(strictExp()).matcher(text).find()
        match (md) {
            case Some(md) => return md.matchStr()
            case None => return ""
        }
    }

    // 宽松匹配，除严格匹配外可匹配部分URL、邮箱、IP地址
    public func relaxed(text: String): String {
        for (re in relaxedExp()) {
            let md = re.matcher(text).find()
            match (md) {
                case Some(md) => 
                    return md.matchStr()
                case None => continue
            }
        }
        return ""
    }

    // 严格匹配 URL scheme
    public func strictMatchingScheme(exp: String, text: String): (String, String) {
        let strictMatching = "(?i)(?:" + exp + ")(?-i)" + pathCont
        try {
            let re = Regex(strictMatching)
            let md = re.matcher(text).find()
            match (md) {
                case Some(md) => return (md.matchStr(), "")
                case None => return ("", "")
            }
        } catch (e: RegexException) {
            return ("", e.toString())
        }
    }
}