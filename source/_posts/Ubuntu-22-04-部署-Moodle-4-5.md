---
title: Ubuntu 22.04 部署 Moodle 4.5
date: 2026-05-04 21:00:00
tags:
  - Moodle
  - Ubuntu
  - Apache
  - PHP
  - MySQL
categories:
  - 技术文档
comments: true
description: 记录在 Ubuntu 22.04 上使用 Apache2、PHP 8.2 和 MySQL 部署 Moodle 4.5 的过程。
---

<div class="showcase-post-layout diary-showcase-layout">

<section class="showcase-card diary-card" style="background: linear-gradient(rgba(255,255,255,.9), rgba(255,255,255,.9)), url('/images/backgrounds/与她＊心渐近柳明日香.png') no-repeat center center; background-size: cover;">

<p class="showcase-quote">"记录一次 Ubuntu 22.04 上部署 Moodle 的完整过程。"</p>

这篇文章记录在 Ubuntu 22.04 上部署 Moodle 4.5 的过程，主要包括 Apache2、PHP 8.2、MySQL、Moodle 源码、数据目录、Apache 虚拟主机和 PHP 参数配置。

</section>

</div>

<!-- more -->

## 一、环境说明

本次部署环境：

```text
系统：Ubuntu 22.04
Web 服务：Apache2
PHP 版本：PHP 8.2
数据库：MySQL
Moodle 版本：MOODLE_405_STABLE
域名：your-domain.com
```

如果你使用的是其他域名，需要把文中的：

```text
your-domain.com
```

替换成自己的域名。

---

## 二、更新系统

先更新软件包列表并升级系统：

```bash
sudo apt update && sudo apt upgrade -y
```

---

## 三、安装 Apache2

安装 Apache：

```bash
sudo apt install apache2 -y
```

启动 Apache：

```bash
sudo systemctl start apache2
```

设置开机自启：

```bash
sudo systemctl enable apache2
```

查看 Apache 状态：

```bash
sudo systemctl status apache2
```

启用 Moodle 常用模块：

```bash
sudo a2enmod rewrite headers proxy_fcgi setenvif
```

重启 Apache：

```bash
sudo systemctl restart apache2
```

---

## 四、添加 PHP 8.2 软件源

Ubuntu 22.04 默认源里的 PHP 版本可能不是你想要的版本，因此这里使用 `ondrej/php` PPA。

安装必要工具：

```bash
sudo apt install software-properties-common -y
```

添加 PHP PPA：

```bash
sudo add-apt-repository ppa:ondrej/php -y
```

更新软件源：

```bash
sudo apt update
```

---

## 五、安装 PHP 8.2 和扩展

安装 PHP 8.2 及 Moodle 常用扩展：

```bash
sudo apt install php8.2 php8.2-cli php8.2-common php8.2-fpm php8.2-mysql php8.2-xml php8.2-mbstring php8.2-curl php8.2-zip php8.2-soap php8.2-intl php8.2-bcmath php8.2-gd php8.2-opcache -y
```

启用 PHP-FPM 配置：

```bash
sudo a2enconf php8.2-fpm
```

重启 PHP-FPM 和 Apache：

```bash
sudo systemctl restart php8.2-fpm
sudo systemctl restart apache2
```

查看 PHP 版本：

```bash
php -v
```

如果能看到 PHP 8.2，说明安装成功。

---

## 六、安装 MySQL

安装 MySQL Server：

```bash
sudo apt install mysql-server -y
```

启动 MySQL：

```bash
sudo systemctl start mysql
```

设置开机自启：

```bash
sudo systemctl enable mysql
```

查看 MySQL 状态：

```bash
sudo systemctl status mysql
```

执行安全初始化：

```bash
sudo mysql_secure_installation
```

根据提示设置安全策略即可。

---

## 七、创建 Moodle 数据库和用户

进入 MySQL：

```bash
sudo mysql -u root -p
```

创建 Moodle 数据库：

```sql
CREATE DATABASE moodle DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

创建数据库用户：

```sql
CREATE USER 'moodleuser'@'localhost' IDENTIFIED BY '12345678';
```

授权：

```sql
GRANT ALL PRIVILEGES ON moodle.* TO 'moodleuser'@'localhost';
```

刷新权限：

```sql
FLUSH PRIVILEGES;
```

退出 MySQL：

```sql
EXIT;
```

> 注意：`12345678` 只适合测试环境。正式环境建议换成更复杂的密码。

---

## 八、安装 Git 和 unzip

安装必要工具：

```bash
sudo apt install git unzip -y
```

---

## 九、下载 Moodle 源码

进入网站目录：

```bash
cd /var/www/html
```

下载 Moodle 4.5 稳定分支：

```bash
sudo git clone --depth=1 --branch MOODLE_405_STABLE https://github.com/moodle/moodle.git moodle
```

如果你想使用 Moodle 官方 Git 地址，也可以使用：

```bash
sudo git clone --depth=1 --branch MOODLE_405_STABLE https://git.moodle.org/git/moodle.git moodle
```

修改 Moodle 目录权限：

```bash
sudo chown -R www-data:www-data /var/www/html/moodle
```

---

## 十、创建 Moodle 数据目录

Moodle 的数据目录不能放在 Web 可直接访问的目录中，因此这里放到：

```text
/var/moodledata
```

创建目录：

```bash
sudo mkdir /var/moodledata
```

修改所有者：

```bash
sudo chown -R www-data:www-data /var/moodledata
```

设置权限：

```bash
sudo chmod -R 770 /var/moodledata
```

---

## 十一、配置 Apache 虚拟主机

创建 Apache 配置文件：

```bash
sudo nano /etc/apache2/sites-available/moodle.conf
```

写入以下内容：

```apache
<VirtualHost *:80>
    ServerAdmin admin@your-domain.com
    ServerName your-domain.com
    DocumentRoot /var/www/html/moodle

    DirectoryIndex index.php index.html

    <Directory /var/www/html/moodle>
        Options FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog ${APACHE_LOG_DIR}/moodle_error.log
    CustomLog ${APACHE_LOG_DIR}/moodle_access.log combined
</VirtualHost>
```

启用 Moodle 站点：

```bash
sudo a2ensite moodle.conf
```

可选：禁用默认站点：

```bash
sudo a2dissite 000-default.conf
```

再次确认启用 rewrite：

```bash
sudo a2enmod rewrite
```

测试 Apache 配置：

```bash
sudo apache2ctl configtest
```

如果输出：

```text
Syntax OK
```

说明配置没有语法错误。

重启 Apache：

```bash
sudo systemctl restart apache2
```

---

## 十二、调整 PHP 参数

Moodle 对 PHP 参数有一定要求，尤其是 `max_input_vars`。

如果你使用 PHP-FPM，编辑：

```bash
sudo nano /etc/php/8.2/fpm/php.ini
```

如果你使用 Apache PHP 模块，编辑：

```bash
sudo nano /etc/php/8.2/apache2/php.ini
```

建议主要修改 PHP-FPM 的配置：

```ini
max_input_vars = 5000
memory_limit = 256M
upload_max_filesize = 100M
post_max_size = 100M
max_execution_time = 300
```

如果文件里已经存在这些项，直接修改值即可。

重启 PHP-FPM：

```bash
sudo systemctl restart php8.2-fpm
```

重启 Apache：

```bash
sudo systemctl restart apache2
```

---

## 十三、配置 PHP OPcache

Moodle 推荐启用 OPcache 以提升性能。

编辑 PHP-FPM 配置：

```bash
sudo nano /etc/php/8.2/fpm/php.ini
```

查找或添加：

```ini
opcache.enable=1
opcache.memory_consumption=128
opcache.max_accelerated_files=10000
opcache.revalidate_freq=60
```

重启服务：

```bash
sudo systemctl restart php8.2-fpm
sudo systemctl restart apache2
```

---

## 十四、访问 Moodle 安装页面

确保域名已经解析到服务器 IP。

然后访问：

```text
http://your-domain.com
```

安装时填写：

```text
数据库类型：MySQL
数据库主机：localhost
数据库名：moodle
数据库用户：moodleuser
数据库密码：12345678
数据目录：/var/moodledata
```

按照页面提示完成安装即可。

---

## 十五、常用检查命令

查看 Apache 状态：

```bash
sudo systemctl status apache2
```

查看 PHP-FPM 状态：

```bash
sudo systemctl status php8.2-fpm
```

查看 MySQL 状态：

```bash
sudo systemctl status mysql
```

查看 Apache 错误日志：

```bash
sudo tail -f /var/log/apache2/moodle_error.log
```

查看 Apache 访问日志：

```bash
sudo tail -f /var/log/apache2/moodle_access.log
```

查看 PHP 版本：

```bash
php -v
```

查看 PHP 模块：

```bash
php -m
```

---

## 十六、常见问题

### 1. 页面显示 403 Forbidden

检查目录权限：

```bash
sudo chown -R www-data:www-data /var/www/html/moodle
sudo chown -R www-data:www-data /var/moodledata
```

检查 Apache 配置：

```bash
sudo apache2ctl configtest
```

重启 Apache：

```bash
sudo systemctl restart apache2
```

---

### 2. Moodle 提示 max_input_vars 太小

编辑 PHP-FPM 配置：

```bash
sudo nano /etc/php/8.2/fpm/php.ini
```

设置：

```ini
max_input_vars = 5000
```

重启：

```bash
sudo systemctl restart php8.2-fpm
sudo systemctl restart apache2
```

---

### 3. Moodle 提示 PHP 扩展缺失

查看已安装扩展：

```bash
php -m
```

如果缺扩展，可以补装，例如：

```bash
sudo apt install php8.2-xml php8.2-mbstring php8.2-curl php8.2-zip php8.2-intl php8.2-soap php8.2-gd php8.2-bcmath -y
```

重启服务：

```bash
sudo systemctl restart php8.2-fpm
sudo systemctl restart apache2
```

---

### 4. 数据库连接失败

检查 MySQL 是否运行：

```bash
sudo systemctl status mysql
```

检查数据库是否存在：

```bash
sudo mysql -u root -p
```

执行：

```sql
SHOW DATABASES;
SELECT User, Host FROM mysql.user;
```

确认存在：

```text
moodle
moodleuser@localhost
```

---

### 5. 域名无法访问

确认 DNS 是否解析到服务器：

```bash
ping your-domain.com
```

确认防火墙是否放行 80 端口：

```bash
sudo ufw status
```

如果启用了 UFW，可以放行 Apache：

```bash
sudo ufw allow 'Apache Full'
```

---

## 十七、完整命令汇总

```bash
# 更新系统
sudo apt update && sudo apt upgrade -y

# 安装 Apache
sudo apt install apache2 -y
sudo systemctl start apache2
sudo systemctl enable apache2
sudo a2enmod rewrite headers proxy_fcgi setenvif
sudo systemctl restart apache2

# 添加 PHP PPA
sudo apt install software-properties-common -y
sudo add-apt-repository ppa:ondrej/php -y
sudo apt update

# 安装 PHP 8.2 和扩展
sudo apt install php8.2 php8.2-cli php8.2-common php8.2-fpm php8.2-mysql php8.2-xml php8.2-mbstring php8.2-curl php8.2-zip php8.2-soap php8.2-intl php8.2-bcmath php8.2-gd php8.2-opcache -y

# 启用 PHP-FPM
sudo a2enconf php8.2-fpm
sudo systemctl restart php8.2-fpm
sudo systemctl restart apache2

# 安装 MySQL
sudo apt install mysql-server -y
sudo systemctl start mysql
sudo systemctl enable mysql
sudo mysql_secure_installation

# 安装工具
sudo apt install git unzip -y

# 下载 Moodle
cd /var/www/html
sudo git clone --depth=1 --branch MOODLE_405_STABLE https://github.com/moodle/moodle.git moodle
sudo chown -R www-data:www-data /var/www/html/moodle

# 创建 Moodle 数据目录
sudo mkdir /var/moodledata
sudo chown -R www-data:www-data /var/moodledata
sudo chmod -R 770 /var/moodledata

# 创建数据库
sudo mysql -u root -p
```

进入 MySQL 后执行：

```sql
CREATE DATABASE moodle DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'moodleuser'@'localhost' IDENTIFIED BY '12345678';
GRANT ALL PRIVILEGES ON moodle.* TO 'moodleuser'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

创建 Apache 配置：

```bash
sudo nano /etc/apache2/sites-available/moodle.conf
```

写入：

```apache
<VirtualHost *:80>
    ServerAdmin admin@your-domain.com
    ServerName your-domain.com
    DocumentRoot /var/www/html/moodle

    DirectoryIndex index.php index.html

    <Directory /var/www/html/moodle>
        Options FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog ${APACHE_LOG_DIR}/moodle_error.log
    CustomLog ${APACHE_LOG_DIR}/moodle_access.log combined
</VirtualHost>
```

启用站点：

```bash
sudo a2ensite moodle.conf
sudo a2dissite 000-default.conf
sudo apache2ctl configtest
sudo systemctl restart apache2
```

修改 PHP 参数：

```bash
sudo nano /etc/php/8.2/fpm/php.ini
```

建议配置：

```ini
max_input_vars = 5000
memory_limit = 256M
upload_max_filesize = 100M
post_max_size = 100M
max_execution_time = 300
```

重启：

```bash
sudo systemctl restart php8.2-fpm
sudo systemctl restart apache2
```

---

## 十八、总结

这次部署主要完成了：

- 安装 Apache2；
- 安装 PHP 8.2 和 Moodle 所需扩展；
- 安装 MySQL；
- 创建 Moodle 数据库和数据库用户；
- 下载 Moodle 4.5 稳定版源码；
- 配置 Moodle 数据目录；
- 配置 Apache 虚拟主机；
- 调整 PHP 参数；
- 通过浏览器完成 Moodle 初始化安装。

后续如果要正式上线，建议继续补充：

- HTTPS 证书；
- 域名解析；
- 防火墙规则；
- 定时备份数据库和 `/var/moodledata`；
- 使用更复杂的数据库密码；
- 配置 Moodle 定时任务 cron。
