package xurls4cj

// 广泛使用的非官方顶级域名
// 源自:
//   - https://en.wikipedia.org/wiki/Pseudo-top-level_domain
//   - https://en.wikipedia.org/wiki/Category:Pseudo-top-level_domains
//   - https://tools.ietf.org/html/draft-grothoff-iesg-special-use-p2p-names-00
//   - https://www.iana.org/assignments/special-use-domain-names/special-use-domain-names.xhtml
let pseudoTLDs: Array<String> = [
	"bit",       // Namecoin
	"example",   // Example domain
	"exit",      // Tor exit node
	"gnu",       // GNS by public key
	"i2p",       // I2P network
	"invalid",   // Invalid domain
	"local",     // Local network
	"localhost", // Local network
	"test",      // Test domain
	"zkey"      // GNS domain name
]
