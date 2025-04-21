<div align="center">
<h1>xurls4cj</h1>
</div>

<p align="center">
<img alt="" src="https://img.shields.io/badge/release-v1.0.0-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjc-v0.53.18-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjcov-99.2%25-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/state-孵化-brightgreen" style="display: inline-block;" />
</p>

## 介绍

xurls4cj 使用正则表达式从文本中精准识别并提取 URL，同时支持提取电子邮箱地址、IP 地址（包括IPv4/IPv6格式）。

项目参考自：https://github.com/mvdan/xurls

### 项目特性

- 支持严格匹配模式，精确识别 URL 

- 支持模糊匹配模式，可用于匹配部分 URL、IP 地址、邮箱地址等

- 支持严格的 URL scheme 匹配模式，只匹配特定 scheme 的 URL

- 引入 AOT（Ahead-of-Time）编译方式，在运行时实时从官网更新 URL scheme、TLD（顶级域名）等数据，确保匹配规则始终最新

- 基于RFC 3987和RFC 4291标准，支持ASCII与Unicode域名，同时兼容多种官方与非官方URL scheme

### 项目计划

1. 2025年4月发布 1.0.0 版本

2. 对项目进行后续维护

## 项目架构

- `doc` 文档目录，用于存放接口文档

- `src` 源码目录，用于存放源代码

- `src/test` 测试文件目录，用于存放测试用例

### 源码目录

```shell
.
├── doc                         # 文档目录
│   └── feature_api.md          # 特性接口文档
├── src                         # 源码目录
│   └── schemes.cj              # URL 方案列表
│   └── tlds_pseudo.cj          # 伪顶级域名列表
│   └── tlds.cj                 # 顶级域名列表  
│   └── unicode.cj              # 允许的 Unicode 字符范围
│   └── xurls.cj                # 提取 URL 的核心正则匹配引擎
│   └── test                    # 测试代码目录
│       └── xurls_test.cj       # xurls 相关功能的测试
├── build.cj                    # 构建脚本
├── cjpm.toml                   # 项目配置文件
├── CHANGLOG.md                 # 变更日志
├── README.md                   # 项目介绍
└── LICENSE                     # 许可证
```

### 接口说明

主要类和函数接口说明，详见 [API](./doc/feature_api.md)


## 使用说明
### 依赖引入

```shell
[dependencies]
    xurls4cj = { git = "https://gitcode.com/jfy13/xurls4cj.git" }
```

### 编译构建

```shell
cjpm update
cjpm build
```

### 构建脚本（可选）

项目中`schemes.cj`和`tlds.cj`是基于以下数据源动态生成的：
- [IANA URI Schemes](https://www.iana.org/assignments/uri-schemes/uri-schemes-1.csv)
- [IANA TLDs](https://data.iana.org/TLD/tlds-alpha-by-domain.txt)
- [Public Suffix List](https://publicsuffix.org/list/effective_tld_names.dat)


仓库中已包含截至最新提交时的预生成版本。如果您希望始终使用最新数据，请将`build.cj`文件移动至仓颉项目主目录下（即与`cjpm.toml`同级），这样编译时相关文件将更新为最新内容。

请注意，仓库会定期更新这些文件，因此您可以放心跳过此步，不会影响项目的正常运行。

### 功能示例
#### 严格匹配

严格匹配方法 `strict` 和 `strictAll` 用于提取文本中标准的 URL。其中， `strict` 返回第一个匹配项， `strictAll` 返回所有匹配项。

示例代码如下：

```cangjie
import xurls4cj.*

main(): Int64 {

    let text1 = "For information, visit https://example.com or see http://test.org."
    let url1 = strict(text1)
    let urls1 = strictAll(text1)

    let text2 = "Invalid：abc://test"
    let url2 = strict(text2)
    let urls2 = strictAll(text2)

    println(url1)
    println(urls1)
    println(url2)
    println(urls2)

    return 0
}
```

执行结果如下：

```shell
https://example.com
[https://example.com, http://test.org]

[]
```

#### 模糊匹配

模糊匹配方法 `relaxed` 和 `relaxedAll` 可识别 URL、电子邮件地址和 IP 地址。其中， `relaxed` 返回第一个匹配项， `relaxedAll` 返回所有匹配项。

示例代码如下：

```cangjie
import xurls4cj.*

main(): Int64 {

    let text1 = """
        For inquiries, email us at contact@my-company.io. 
        Check out our site at www.test-site.com.
        Server logs show connections from 172.16.254.1 and 2001:0db8:85a3::8a2e:370:7334.
    """

    let url1 = relaxed(text1)
    let urls1 = relaxedAll(text1)

    let text2 = "You can visit www.example.com or http://test-site.com/page?query=1."
    let url2 = relaxed(text2)
    let urls2 = relaxedAll(text2)

    println(url1)
    println(urls1)
    println(url2)
    println(urls2)

    return 0
}
```

执行结果如下：

```shell
www.test-site.com
[www.test-site.com, contact@my-company.io, 172.16.254.1, 2001:0db8:85a3::8a2e:370:7334]
http://test-site.com/page?query=1
[http://test-site.com/page?query=1, www.example.com, test-site.com/page?query=1]
```

#### 特定 scheme 严格匹配

`strictMatchingScheme` 和 `strictMatchingSchemeAll` 用于匹配特定 scheme 的 URL，支持所有 IANA 分配的 scheme ，详见[schemes.cj](./src/schemes.cj)。其中，`strictMatchingScheme` 返回第一个匹配项， `strictMatchingSchemeAll` 返回所有匹配项。

示例代码如下：

```cangjie
import xurls4cj.*

main(): Int64 {

    let text = """
        You can download files from ftp://ftp.example.com/file.zip.
        Our secure site is available at https://secure-site.org.
        Try connecting via ssh://192.168.1.1 for remote access.
    """

    let (url, err1) = strictMatchingScheme("https", text)
    match (err1) {
        case None => println(url)
        case Some(e) => throw e
    }

    let (urls, err2) = strictMatchingSchemeAll("ftp", text)
    match (err2) {
        case None => println(urls)
        case Some(e) => throw e
    }

    return 0
}
```

执行结果如下：

```shell
https://secure-site.org
[ftp://ftp.example.com/file.zip]
```

## 约束与限制
在下述版本验证通过：
```shell
Cangjie Version: 0.53.18
```

## 开源协议
[MIT License](./LICENSE)

## 参与贡献

本项目由 [SIGCANGJIE / 仓颉兴趣组](https://gitcode.com/SIGCANGJIE) 实现并维护。技术支持和意见反馈请提Issue。

欢迎给我们提交PR，欢迎参与任何形式的贡献。

本项目committer：[@jfy13](https://gitcode.com/jfy13)

This project is supervised by [@zhangyin_gitcode](https://gitcode.com/zhangyin_gitcode) (HUAWEI Developer Advocate).

![](https://raw.gitcode.com/SIGCANGJIE/homepage/attachment/uploads/9b648c07-efc2-4eb3-b02f-eab18c77beea/devadvocate.png)