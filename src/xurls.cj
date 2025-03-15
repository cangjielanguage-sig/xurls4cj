package xurls4cj

import std.regex.*


	// pathCont is based on https://www.rfc-editor.org/rfc/rfc3987#section-2.2
	// but does not match separators anywhere or most puncutation in final position,
	// to avoid creating asymmetries like
	// "Did you know that **<a href="...">https://example.com/**</a> is reserved for documentation?"
	// from "Did you know that **https://example.com/** is reserved for documentation?".
const unreservedChar = "a-zA-Z0-9\\-._~"
const endUnreservedChar = "a-zA-Z0-9\\-_~"
const midSubDelimChar = "!$&'*+,;="
const endSubDelimChar = "$&+="
const midIPathSegmentChar = unreservedChar + "%" + midSubDelimChar + ":@"// + allowedUcsChar 
const endIPathSegmentChar = endUnreservedChar + "%" + endSubDelimChar //+ allowedUcsCharMinusPunc
const iPrivateChar = "\u{E000}-\u{F8FF}\u{F0000}-\u{FFFFD}\u{100000}-\u{10FFFD}"
const midIChar = "/?#\\\\" + midIPathSegmentChar + iPrivateChar
const endIChar = "/#" + endIPathSegmentChar + iPrivateChar
const wellParen = "\\((?:[" + midIChar + "]|\\([" + midIChar + "]*\\))*\\)"
const wellBrack = "\\[(?:[" + midIChar + "]|\\[[" + midIChar + "]*\\])*\\]"
const wellBrace = "\\{(?:[" + midIChar + "]|\\{[" + midIChar + "]*\\})*\\}"
const wellAll = wellParen + "|" + wellBrack + "|" + wellBrace
const pathCont = "(?:[" + midIChar + "]*(?:" + wellAll + "|[" + endIChar + "]))+"

const letter = "\\w"
const mark =  "\\" //TODO
const number = "\\d"
const iriChar = letter + mark + number
const iri = "[" + iriChar + "](?:[" + iriChar + "\\-]*[" + iriChar + "])?"
const subdomain = "(?:" + iri + "\\.)+"
const octet = "(?:25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9][0-9]|[0-9])"
const ipv4Addr = octet + "\\." + octet + "\\." + octet + "\\." + octet

	// ipv6Addr is based on https://datatracker.ietf.org/doc/html/rfc4291#section-2.2
	// with a specific alternative for each valid count of leading 16-bit hexadecimal "chomps"
	// that have not been replaced with a "::" elision.
const h4 = "[0-9a-fA-F]{1,4}"
const ipv6AddrMinusEmpty = "(?:" +
		// 7 colon-terminated chomps, followed by a final chomp or the rest of an elision.
		"(?:" + h4 + ":){7}(?:" + h4 + "|:)|" +
		// 6 chomps, followed by an IPv4 address or elision with final chomp or final elision.
		"(?:" + h4 + ":){6}(?:" + ipv4Addr + "|:" + h4 + "|:)|" +
		// 5 chomps, followed by an elision with optional IPv4 or up to 2 final chomps.
		"(?:" + h4 + ":){5}(?::" + ipv4Addr + "|(?::" + h4 + "){1,2}|:)|" +
		// 4 chomps, followed by an elision with optional IPv4 (optionally preceded by a chomp) or
		// up to 3 final chomps.
		"(?:" + h4 + ":){4}(?:(?::" + h4 + "){0,1}:" + ipv4Addr + "|(?::" + h4 + "){1,3}|:)|" +
		// 3 chomps, followed by an elision with optional IPv4 (preceded by up to 2 chomps) or
		// up to 4 final chomps.
		"(?:" + h4 + ":){3}(?:(?::" + h4 + "){0,2}:" + ipv4Addr + "|(?::" + h4 + "){1,4}|:)|" +
		// 2 chomps, followed by an elision with optional IPv4 (preceded by up to 3 chomps) or
		// up to 5 final chomps.
		"(?:" + h4 + ":){2}(?:(?::" + h4 + "){0,3}:" + ipv4Addr + "|(?::" + h4 + "){1,5}|:)|" +
		// 1 chomp, followed by an elision with optional IPv4 (preceded by up to 4 chomps) or
		// up to 6 final chomps.
		"(?:" + h4 + ":){1}(?:(?::" + h4 + "){0,4}:" + ipv4Addr + "|(?::" + h4 + "){1,6}|:)|" +
		// elision, followed by optional IPv4 (preceded by up to 5 chomps) or
		// up to 7 final chomps.
		// ":" is an intentionally omitted alternative, to avoid matching "::".
		":(?:(?::" + h4 + "){0,5}:" + ipv4Addr + "|(?::" + h4 + "){1,7})" +
		")"
const ipv6Addr = "(?:" + ipv6AddrMinusEmpty + "|::)"
const ipAddrMinusEmpty = "(?:" + ipv6AddrMinusEmpty + "|\b" + ipv4Addr + "\b)"
const port = "(?::[0-9]+)?"


let schemesNoAuthority = [
	"bitcoin", // Bitcoin
	"cid",     // Content-ID
	"file",    // Files
	"geo",     // Geographic location
	"magnet",  // Torrent magnets
	"mailto",  // Mail
	"matrix",  // Matrix
	"mid",     // Message-ID
	"sms",     // SMS
	"tel",     // Telephone
	"xmpp"     // XMPP
]

let schemesUnofficial = [
	"gemini",        // gemini
	"jdbc",          // Java database Connectivity
	"moz-extension", // Firefox extension
	"postgres",      // PostgreSQL (short form)
	"postgresql",    // PostgreSQL
	"slack",         // Slack
	"zoommtg",       // Zoom (desktop)
	"zoomus"         // Zoom (mobile) 
]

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
/*
func strictExp(): String { //TODO
    let schemes = "(?:(?i)(?:" + anyOf(Schemes) + "|" + anyOf(schemesUnofficial) + ")://|" + anyOf(schemesNoAuthority) + ":)"
    return schemes + pathCont
}

func relaxedExp(): String {
    let asciiTLDs: Array<String> =[]
    let unicodeTLDs: Array<String> = []

   
}*/