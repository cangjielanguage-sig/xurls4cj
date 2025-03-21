package xurls4cj

import net.http.*
import net.tls.*
import std.collection.*
import std.fs.*
import std.io.*
import std.log.*
import std.os.*

const schemePath = "./src/schemes.cj"
var schemesTmpl = """
package xurls4cj

// Schemes is a sorted list of all IANA assigned schemes.
//
// Source: https://www.iana.org/assignments/uri-schemes/uri-schemes-1.csv
    
let schemes: Array<String> = [
"""

func schemeList(): ArrayList<String> {
    let logger: SimpleLogger = SimpleLogger()
    var tls_config = TlsClientConfig()
    tls_config.verifyMode = CertificateVerifyMode.TrustAll
    let client = ClientBuilder().tlsConfig(tls_config).build()
    let resp = client.get("https://www.iana.org/assignments/uri-schemes/uri-schemes-1.csv")
    if (resp.status != HttpStatusCode.STATUS_OK) {
        logger.log(LogLevel.ERROR, "get scheme list failed, status code is ${resp.status}")
    }

    let buf = Array<UInt8>(4096, item: 0)
    var bytesRead = 1
    var data: String = ""
    while (bytesRead > 0) {
        bytesRead = resp.body.read(buf)
        if (bytesRead > 0) {
            data += String.fromUtf8(buf[0..bytesRead])
        }
    }
    client.close()

    let lines = data.split("\n")
    let schemes = ArrayList<String>(lines.size)

    for (line in lines[1..lines.size - 1]) {
        let record = line.split(",")
        if (record[0].contains("OBSOLETE") || record[0].contains(" ")) {
            // skip obsolete schemes and blank cells; note the scheme column is abused
            continue
        }
        schemes.append(record[0])
    }

    return schemes
}

func writeSchemes(schemes: ArrayList<String>) {
    var f: File = File(schemePath, OpenOption.CreateOrTruncate(true))
    if (f.canWrite()) {
        for (i in 0..schemes.size) {
            schemesTmpl += ("    \"${schemes[i]}\"")
            if (i < schemes.size - 1) {
                schemesTmpl += ", \n"
            } else {
                schemesTmpl += "\n"
            }
        }

        schemesTmpl += "]"

        f.write(schemesTmpl.toArray())
        f.close()
    } else {
        throw Exception("cannot write to ${schemePath}")
    }
}
