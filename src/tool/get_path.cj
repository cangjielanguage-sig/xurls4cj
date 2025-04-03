package xurls4cj.tool

import cangjie_toml.cangjie_toml.*
import std.fs.Path as LocalPath
import serialization.serialization.*
import std.collection.*
import std.os.*

// Reference:
// https://gitcode.com/PermissionDog/cjfs

public func getRootPath(path: String, module!: String = ""): LocalPath {
    // 仅从当前目录获取文件
    if (module == "") {
        return LocalPath(path)
    }

    // 根据 cjpm.lock 内的源码目录获取文件，如获取不到则从当前目录获取
    try {
        return getCjpmPath(module).join(path)
    } catch (_: Exception) {
        return LocalPath(path)
    }
}

func getCjpmPath(module: String): LocalPath {
    // toml4cj 仅支持读取扩展名为 .toml 的文件
    let cjpmLock = DataModel.fromTomlFile("cjpm.lock") |> CjpmLock.deserialize
    let commitId = cjpmLock.requires[module].commitId
    return homeDir().info.path
        .join(".cjpm").join("git")
        .join(module).join(commitId)
}

class CjpmLock <: Serializable<CjpmLock> {
    public CjpmLock(
        public var version: Int64,
        public var requires: HashMap<String, Require>
    ) {}
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("version", version))
            .add(field("requires", requires))
    }
    public static func deserialize(dm: DataModel): CjpmLock {
        let dms = match (dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return CjpmLock(
            Int64.deserialize(dms.get("version")),
            HashMap<String, Require>.deserialize(dms.get("requires"))
        )
    }
}

class Require <: Serializable<Require> {
    public Require(
        public var commitId: String,
        public var git: String
    ) {}
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field<String>("commitId", commitId))
            .add(field<String>("git", git))
    }
    public static func deserialize(dm: DataModel): Require {
        let dms = match (dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return Require(
            String.deserialize(dms.get("commitId")),
            String.deserialize(dms.get("git"))
        )
    }
}
