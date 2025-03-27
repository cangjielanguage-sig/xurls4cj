package xurls4cj

import net.http.*
import net.tls.*
import std.log.*
import std.io.*
import std.fs.*
import std.collection.*
import std.core.*
import std.regex.*
import std.unicode.*

const tldPath = "./src/tlds.cj"
var tldsTmpl = """
package xurls4cj

// 所有公共顶级域名
// 由 tldsgen.cj 生成
// 源自:
//   - https://data.iana.org/TLD/tlds-alpha-by-domain.txt
//   - https://publicsuffix.org/list/effective_tld_names.dat

let TLDs: Array<String> = [
"""

func cleanTLD(tld: String): String {
    let tldLower = tld.toLower()
    if (tldLower.startsWith("xn--")) {
        return ""
    }
    return tldLower
}


func fetchFromURL(url: String, pat: String, tldSet: Map<String, Bool>) {
    let logger: SimpleLogger = SimpleLogger()
    var tls_config = TlsClientConfig()
    tls_config.verifyMode = CertificateVerifyMode.TrustAll
    let client = ClientBuilder().tlsConfig(tls_config).build()
    let resp = client.get(url)
    if(resp.status != HttpStatusCode.STATUS_OK){
        logger.log(LogLevel.ERROR, "${resp.status}")
    }

    let buf = Array<UInt8>(4096, item: 0)
    let byteBuffer = ByteArrayStream()
    var bytesRead = 1
    var data: String = ""
    while (bytesRead > 0) {
        bytesRead = resp.body.read(buf)

        if (bytesRead > 0) {
            byteBuffer.write(buf[0..bytesRead])
        }
    }

    data += String.fromUtf8(byteBuffer.readToEnd())

    client.close()

    let lines = data.split("\n")
    for (line in lines) {
        let md = Regex(pat).matcher(line).find()
        match (md){
            case Some(md) => 
                tldSet.put(cleanTLD(md.matchStr()), true)
            case None => continue
        }
    }

}


func tldList(): ArrayList<String> {
    var tldSet: Map<String, Bool> = HashMap<String, Bool>()

    fetchFromURL("https://data.iana.org/TLD/tlds-alpha-by-domain.txt", "^[^#]+$", tldSet)
    fetchFromURL("https://publicsuffix.org/list/effective_tld_names.dat", "^[^/.]+$", tldSet)

    let tlds = ArrayList<String>()
    for (tld in tldSet) {
        tlds.append(tld[0])
    }

    return tlds
}

func writeTlds(tlds: ArrayList<String>) {
    var f: File = File(tldPath ,OpenOption.CreateOrTruncate(true))
    if (f.canWrite()) {
        for (i in 0..tlds.size) {
            tldsTmpl += ("    \"${tlds[i]}\"")
            if (i < tlds.size - 1) {
                tldsTmpl += ", \n"
            } else {
                tldsTmpl += "\n"
            }
        }

        tldsTmpl += "]"

        f.write(tldsTmpl.toArray())
        f.close()
    } else {
        throw Exception("cannot write to ${tldPath}")
    }

}