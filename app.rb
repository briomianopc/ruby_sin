require 'fileutils'

# 1. 动态获取环境变量
# Koyeb/Heroku 部署时会自动注入 PORT 和 UUID
PORT = ENV['PORT'] || '8080'
UUID = ENV['UUID'] || '86c50e3a-5b87-49dd-bd20-03c7f2735e40'

# Xray 版本
XRAY_VERSION = 'v1.8.4'
XRAY_URL = "https://github.com/XTLS/Xray-core/releases/download/#{XRAY_VERSION}/Xray-linux-64.zip"

def download_and_install
  # 如果 Xray 不存在，则下载
  unless File.exist?('xray')
    puts "--> [Ruby] Detected Rails 8 env, initializing Xray..."
    puts "--> [Ruby] Downloading Xray Core from #{XRAY_URL}"
    
    # 使用 curl 下载 (-L 跟踪重定向)
    # 捕获系统调用的结果，确保成功
    unless system("curl -L -o xray.zip #{XRAY_URL}")
      abort "--> [Ruby] Error: Failed to download Xray."
    end
    
    puts "--> [Ruby] Unzipping..."
    system("unzip -o xray.zip > /dev/null 2>&1")
    
    puts "--> [Ruby] Setting permissions..."
    system("chmod +x xray")
  end
end

def generate_config
  puts "--> [Ruby] Generating config for PORT: #{PORT}"
  
  # 读取当前目录下的 config.json 模板
  template = File.read('config.json')
  
  # 替换模板变量
  config_content = template.gsub('PORT_PLACEHOLDER', PORT.to_s)
                           .gsub('UUID_PLACEHOLDER', UUID)
  
  # 写入实际运行的配置文件
  File.write('config_run.json', config_content)
end

def start_xray
  puts "--> [Ruby] Starting Xray Core via exec..."
  
  # 关键点：使用 exec 替换当前 Ruby 进程
  # 这样可以释放 Ruby 占用的 50MB+ 内存，只保留 Xray (约 15MB)
  exec "./xray -c config_run.json"
end

# 主程序入口
$stdout.sync = true # 确保日志实时输出
download_and_install
generate_config
start_xray
