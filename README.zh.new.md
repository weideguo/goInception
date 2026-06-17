#### 编译打包成docker镜像
```bash
docker build -t goinception:20260617 .
```

#### 额外说明
* 运行镜像需要锁定在`alpine:3.20.3`，使用`3.24.0`会导致`pt-online-schema-change`出现SSL报错。
