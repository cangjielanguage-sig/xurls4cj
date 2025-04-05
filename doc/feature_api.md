# xurls4cj

## 介绍
xurls4cj 使用正则表达式从文本中精准识别并提取 URL，同时支持提取电子邮箱地址、IP 地址（包括IPv4/IPv6格式）。

## 主要接口

```cangjie
/*
* 执行严格的 URL 匹配，返回输入文本中的第一个完全匹配的 URL
* 参数text-需要匹配的输入文本
* 返回值-匹配到的第一个 URL，如果没有匹配项，则返回空字符串
*/
public func strict(text: String): String

/*
* 执行模糊的 URL 匹配，可识别 URL、电子邮件地址和 IP 地址，返回输入文本中的第一个匹配项
* 优先级为：标准 URL > 部分 URL > 电子邮件地址 > IP 地址 
* 参数text-需要匹配的输入文本
* 返回值-匹配到的第一个 URL、电子邮件或 IP 地址，如果没有匹配项，则返回空字符串
*/
public func relaxed(text: String): String

/*
* 执行特定 scheme 的严格 URL 匹配，仅返回符合指定 scheme 的第一个匹配 URL
* 参数scheme-需要匹配的 URL scheme（如 http、https）
* 参数text-需要匹配的输入文本
* 返回值-第一个元素为匹配到的 URL，第二个元素为错误信息（如果有异常发生，则返回错误信息，否则为空字符串）
*/
public func strictMatchingScheme(scheme: String, text: String): (String, String) 

/*
* 执行严格的 URL 匹配，返回文本中所有符合规则的 URL
* 参数text-需要匹配的输入文本
* 返回值-包含所有匹配 URL 的列表，如果没有匹配项，则返回空列表
*/
public func strictAll(text: String): ArrayList<String> 

/*
* 执行模糊的 URL 匹配，可识别 URL、电子邮件地址和 IP 地址，并返回所有符合条件的匹配项
* 顺序为：标准 URL > 部分 URL > 电子邮件地址 > IP 地址 
* 参数text-需要匹配的输入文本
* 返回值-包含所有匹配项（URL、电子邮件或 IP 地址）的列表，如果没有匹配项，则返回空列表
*/
public func relaxedAll(text: String): ArrayList<String> 

/*
* 执行特定 scheme 的严格 URL 匹配，返回文本中所有符合指定 scheme 的 URL
* 参数scheme-需要匹配的 URL scheme（如 http、https）
* 参数text-需要匹配的输入文本
* 返回值-第一个元素为匹配到的所有 URL 的列表，第二个元素为错误信息（如果有异常发生，则返回错误信息，否则为空字符串）
*/
public func strictMatchingSchemeAll(scheme: String, text: String): (ArrayList<String>, String) 
```