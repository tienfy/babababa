# 阿里云服务器开发环境配置套件

## 📦 套件内容

本套件包含完整的阿里云服务器开发环境自动化配置工具和文档：

| 文件 | 说明 |
|------|------|
| `setup.ps1` | PowerShell自动化安装脚本 |
| `阿里云服务器开发环境配置详细步骤.md` | 详细配置文档和操作指南 |

## 🚀 快速开始

### 方式一：使用自动化脚本（推荐）

1. **以管理员身份打开PowerShell**
   - 按 `Win + X`
   - 选择 "Windows PowerShell (管理员)" 或 "终端 (管理员)"

2. **设置执行策略**
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
   ```

3. **进入脚本目录**
   ```powershell
   cd "C:\Users\Administrator\Desktop\新建文件夹"
   ```

4. **运行自动化脚本**
   ```powershell
   .\setup.ps1
   ```

### 方式二：手动配置

如果您想手动配置每个工具，请参考详细文档：
- 📖 [阿里云服务器开发环境配置详细步骤.md](阿里云服务器开发环境配置详细步骤.md)

## 🛠️ 配置工具清单

脚本将自动安装和配置以下工具：

| 工具 | 版本 | 端口/说明 |
|------|------|-----------|
| Java | 11 | JDK开发环境 |
| Maven | 3.8.6 | 项目构建工具 |
| Git | 最新版 | 版本控制 |
| MySQL | 8.0 | 3306端口 |
| Redis | 5.0.14 | 6379端口 |
| Consul | 1.15.2 | 8500端口（服务注册中心） |
| VS Code | 最新版 | 代码编辑器 |
| Postman | 最新版 | API测试工具 |

## 📋 配置后操作

脚本运行完成后，请按以下步骤继续：

### 1. 创建MySQL数据库
```powershell
# 登录MySQL
mysql -u root -p

# 在MySQL命令行中执行
CREATE DATABASE ecommerce_autosys CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

# 退出MySQL
exit;
```

### 2. 启动Consul
```powershell
consul agent -dev
```
访问：http://localhost:8500

### 3. 克隆项目代码
```powershell
# 创建项目目录
New-Item -ItemType Directory -Path D:\projects\autosys -Force
Set-Location D:\projects\autosys

# 克隆代码（替换为您的实际仓库URL）
git clone https://github.com/your-username/your-project.git .
```

### 4. 构建项目
```powershell
cd cloud-server
mvn clean install -DskipTests
```

### 5. 启动服务

**启动Consul（新窗口）：**
```powershell
consul agent -dev
```

**启动用户服务（新窗口）：**
```powershell
cd D:\projects\autosys\cloud-server\user-service
mvn spring-boot:run
```

**启动认证服务（新窗口）：**
```powershell
cd D:\projects\autosys\cloud-server\auth-service
mvn spring-boot:run
```

## 🔍 验证安装

脚本运行完成后，您可以手动验证各工具是否安装成功：

```powershell
# Java
java -version

# Maven
mvn -version

# Git
git --version

# Redis
redis-cli ping

# Consul
consul version
```

## 📖 详细文档

完整的配置指南、API测试示例和问题解决方案请查看：
- 📖 [阿里云服务器开发环境配置详细步骤.md](阿里云服务器开发环境配置详细步骤.md)

## ⚠️ 注意事项

1. **管理员权限**：运行脚本需要管理员权限
2. **网络连接**：确保网络连接正常，脚本需要下载安装包
3. **MySQL安装**：MySQL需要图形界面配置，请记住设置的root密码
4. **端口占用**：确保8500、3306、6379、8081、8082等端口未被占用
5. **重启生效**：部分环境变量可能需要重启计算机后完全生效

## 🆘 常见问题

### 问题1：脚本无法执行
```powershell
# 解决方案：设置执行策略
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
```

### 问题2：端口被占用
```powershell
# 查看端口占用
netstat -ano | findstr :8080

# 结束进程（替换<PID>）
taskkill /PID <PID> /F
```

更多问题解决方案请查看详细文档。

## 📞 获取帮助

如遇到问题，请：
1. 查看详细文档：[阿里云服务器开发环境配置详细步骤.md](阿里云服务器开发环境配置详细步骤.md)
2. 检查各服务的日志文件
3. 确认配置文件正确

---

**版本**：1.0  
**更新日期**：2024-01-01  
**适用系统**：Windows Server/Windows 10/11
