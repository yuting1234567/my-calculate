# 全功能 Web 计算器（前后端分离）

一个基于 Spring Boot + 原生前端实现的 Web 计算器。前端负责界面与输入处理，后端负责表达式的安全解析与计算，采用前后端分离架构，通过 JSON 接口通信。

## 功能特性

- 支持加、减、乘、除、括号、小数点、百分号（`%`）运算
- 自动处理运算符优先级与括号嵌套（如 `2+3*4` 正确返回 `14`）
- 支持鼠标点击与键盘两种输入方式
- 后端对输入做白名单校验，拒绝非法字符，保障计算安全
- 完善的错误处理：除零、非法表达式等情况返回友好提示而非崩溃
- 实时显示当前时间

## 技术栈

| 层 | 技术 |
|---|---|
| 后端 | Java 17、Spring Boot 3.5、Spring MVC |
| 表达式解析 | exp4j |
| 前端 | JSP、原生 JavaScript、CSS |
| 构建工具 | Maven |
| 内置服务器 | Tomcat（Spring Boot 内嵌） |

## 项目结构

```
Calculate3/
├── src/main/java/com/yuting/calculator/calculate2/
│   ├── Calculate3Application.java   # Spring Boot 启动类
│   ├── PageController.java          # 返回计算器页面
│   └── Calculate3Controller.java    # 核心：接收表达式、校验、计算、返回结果
├── src/main/resources/
│   └── application.properties       # 配置（视图前缀/后缀等）
├── src/main/webapp/WEB-INF/jsp/
│   └── index.jsp                    # 前端页面 + 交互逻辑
├── src/main/resources/static/css/
│   └── calculator.css               # 样式
└── pom.xml                          # Maven 依赖配置
```

## 如何运行

### 环境要求

- JDK 17 或以上
- Maven 3.6 或以上（或使用项目自带的 mvnw）

### 启动步骤

1. 克隆项目到本地
   ```bash
   git clone https://github.com/yuting1234567/my-calculate.git
   cd my-calculate
   ```
2. 启动项目
   ```bash
   ./mvnw spring-boot:run
   ```
   （Windows 使用 `mvnw.cmd spring-boot:run`）
3. 打开浏览器访问
   ```
   http://localhost:8888/
   ```

## 实现亮点

### 1. 前后端分离的接口设计

前端通过 POST 请求将表达式以 JSON 格式（`{"expression": "2+3*4"}`）发送到 `/calculate` 接口，后端计算后返回 JSON 结果（`{"ok": true, "result": "14"}`）。后端只负责数据，界面展示完全交给前端。

### 2. 不信任外部输入的安全设计

后端不直接计算前端传入的字符串，而是先用正则白名单 `^[0-9()+\-*/.\s%]+$` 校验，只放行数字与合法运算符，从源头杜绝恶意输入。计算使用专门的 exp4j 库而非 `eval`，避免任意代码执行风险。

### 3. 分层的错误处理

- 字符非法 → 返回 HTTP 400（请求本身有误）
- 表达式合法但结果无意义（如除零得到 Infinity/NaN）→ 返回 HTTP 422（无法处理）
- 其它未预料的异常 → 由 try-catch 兜底，记录日志并返回友好错误

### 4. 计算结果的精度处理

使用 `BigDecimal` 控制有效数字位数，并去除末尾无意义的零（如 `14.0` → `14`），避免浮点误差导致的 `0.30000000000000004` 这类显示问题。

## 已知问题与未来改进

- [ ] 部分罕见的连续输入边界（如 `0%`、`5+%`）目前依赖后端兜底，前端可进一步优化提示
- [ ] 计划增加计算历史记录功能
- [ ] 计划支持科学计算（exp4j 已支持 sin/cos 等函数，可扩展）

## 作者

 
 如有问题欢迎提 Issue 
