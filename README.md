# AWS CLI/Copilot 設定移行パッケージ

このパッケージは、AWS CLIとAWS Copilotの設定を別のMac（macOS）に移行するためのものです。

## ⚠️ 重要: Git管理について

このリポジトリは**セキュリティのため、AWS認証情報（credentials）を含めていません**。

- `.gitignore`により`credentials`ファイルは除外されています
- `credentials.template`をコピーして使用してください
- 実際の認証情報は安全な方法で別途転送してください

## パッケージ内容

```
aws-migration-package/
├── .gitignore               # Git除外設定
├── README.md                # このファイル
├── install.sh               # 自動インストールスクリプト
├── config                   # AWS CLI設定ファイル
├── credentials.template     # AWS認証情報テンプレート
└── zshrc-aws-config.sh      # zsh環境変数設定
```

### 認証情報の設定方法

GitHubからクローンした後、以下の手順で認証情報を設定してください:

```bash
# テンプレートをコピー
cp credentials.template credentials

# エディタで開いて実際の認証情報を入力
nano credentials  # またはvim, code など
```

`credentials`ファイルの内容:
```ini
[default]
aws_access_key_id = YOUR_ACTUAL_ACCESS_KEY_ID
aws_secret_access_key = YOUR_ACTUAL_SECRET_ACCESS_KEY

[claude-code]
aws_access_key_id = YOUR_ACTUAL_ACCESS_KEY_ID
aws_secret_access_key = YOUR_ACTUAL_SECRET_ACCESS_KEY
```

## 移行元の設定情報

- **AWS CLI バージョン**: 2.31.17
- **AWS Copilot バージョン**: 1.34.1
- **デフォルトリージョン**: ap-northeast-1 (東京)
- **デフォルトプロファイル**: claude-code

### プロファイル構成
- `default`: JSON出力形式
- `claude-code`: YAML出力形式

## 移行手順

### 方法1: 自動インストール（推奨）

1. このフォルダを新しいMacにコピー
2. ターミナルで以下を実行:

```bash
cd /path/to/aws-migration-package
./install.sh
```

3. スクリプトの指示に従ってインストールを完了
4. ターミナルを再起動または以下を実行:

```bash
source ~/.zshrc
```

5. 動作確認:

```bash
aws sts get-caller-identity
aws configure list
```

### 方法2: 手動インストール

#### 1. AWS CLIのインストール

```bash
# Homebrewを使用
brew install awscli

# バージョン確認
aws --version
```

#### 2. AWS Copilotのインストール

```bash
# Homebrewを使用
brew tap aws/tap
brew install aws/tap/copilot-cli

# バージョン確認
copilot --version
```

#### 3. AWS設定ファイルのコピー

```bash
# .awsディレクトリの作成
mkdir -p ~/.aws

# 既存の設定がある場合はバックアップ
[ -d ~/.aws ] && cp -r ~/.aws ~/.aws.backup.$(date +%Y%m%d)

# 設定ファイルのコピー
cp config ~/.aws/config
cp credentials ~/.aws/credentials

# パーミッションの設定（重要）
chmod 600 ~/.aws/config
chmod 600 ~/.aws/credentials
```

#### 4. zsh環境変数の設定

`~/.zshrc`に以下を追加:

```bash
# AWS CLI Configuration
export AWS_REGION='ap-northeast-1'
export AWS_PROFILE=claude-code
```

または、以下のコマンドで追加:

```bash
cat zshrc-aws-config.sh >> ~/.zshrc
```

#### 5. 設定の反映

```bash
source ~/.zshrc
```

## 動作確認

### 1. AWS認証情報の確認

```bash
aws sts get-caller-identity
```

正常に動作する場合、以下のような出力が表示されます:

```yaml
UserId: AIDAXXXXXXXXXXXXXXXXX
Account: "123456789012"
Arn: arn:aws:iam::123456789012:user/username
```

### 2. 設定の確認

```bash
# AWS設定の表示
aws configure list

# 環境変数の確認
echo $AWS_REGION        # ap-northeast-1
echo $AWS_PROFILE       # claude-code

# プロファイル一覧
aws configure list-profiles
```

### 3. リージョン・エンドポイント確認

```bash
# デフォルトリージョンでのS3バケット一覧
aws s3 ls

# 特定のリージョンを指定
aws ec2 describe-instances --region ap-northeast-1
```

### 4. Copilotの動作確認

```bash
# Copilotバージョン確認
copilot --version

# Copilotアプリケーション一覧（既存のアプリがある場合）
copilot app ls
```

## トラブルシューティング

### 認証エラーが発生する場合

```bash
# 認証情報の確認
aws configure list

# 手動で認証情報を再設定
aws configure --profile claude-code
```

### 環境変数が反映されない場合

```bash
# シェルの再起動
exec zsh

# または
source ~/.zshrc
```

### パーミッションエラー

```bash
# AWS設定ファイルのパーミッション修正
chmod 600 ~/.aws/config
chmod 600 ~/.aws/credentials
```

### プロファイルの切り替え

```bash
# 一時的に別のプロファイルを使用
export AWS_PROFILE=default

# または、コマンドごとに指定
aws s3 ls --profile default
```

## セキュリティに関する注意事項

⚠️ **重要**: AWS認証情報の安全な管理

### Git管理されているファイル

このリポジトリに含まれる**安全なファイル**:
- `config` - AWS設定（リージョン、出力形式のみ）
- `credentials.template` - テンプレートファイル（実際の認証情報なし）
- `install.sh` - インストールスクリプト
- `zshrc-aws-config.sh` - 環境変数設定

### Git管理から除外されているファイル（.gitignore）

以下のファイルは**絶対にGitにコミットされません**:
- `credentials` - AWS認証情報（機密情報）
- `*.backup` - バックアップファイル

### 認証情報の安全な転送方法

実際の`credentials`ファイルは別途、以下の方法で転送してください:

1. **1Password/Bitwarden等のパスワードマネージャー** （最も推奨）
   - セキュアノートとして保存・共有

2. **USBメモリを使用**
   - 暗号化されたUSBメモリを使用
   - 転送後はUSBメモリを安全に消去

3. **セキュアな転送**
   - AirDropを使用（同一ネットワーク内）
   - 暗号化されたクラウドストレージ（一時的）
   - SCPやRsyncを使用（SSH経由）

### 認証情報管理のベストプラクティス

✅ **推奨される方法**:
- このGitHubリポジトリをクローン
- `credentials.template`から`credentials`を作成
- パスワードマネージャーから認証情報を安全に貼り付け

❌ **絶対にしてはいけないこと**:
- `credentials`ファイルをGitにコミット
- メールで送信
- 公開チャットに貼り付け
- スクリーンショットを共有

## 追加設定（オプション）

### AWS SSOの設定（推奨）

より安全な認証方法としてAWS SSOの使用を検討してください:

```bash
aws configure sso
```

### MFA（多要素認証）の設定

```bash
# MFAデバイスの登録と使用
aws sts get-session-token --serial-number arn:aws:iam::123456789012:mfa/user --token-code 123456
```

### 複数リージョンの設定

`~/.aws/config`に追加のプロファイルを設定:

```ini
[profile tokyo]
region = ap-northeast-1
output = json

[profile oregon]
region = us-west-2
output = json
```

## 参考リンク

- [AWS CLI公式ドキュメント](https://docs.aws.amazon.com/cli/)
- [AWS Copilot公式ドキュメント](https://aws.github.io/copilot-cli/)
- [AWS設定ファイルのベストプラクティス](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-files.html)

## サポート

問題が発生した場合:

1. このREADMEのトラブルシューティングセクションを確認
2. AWS CLIのログを確認: `aws configure list --debug`
3. AWS公式ドキュメントを参照

---

**作成日**: 2025-10-17
**元のシステム**: macOS (Darwin 24.5.0)
**AWS CLI**: 2.31.17
**AWS Copilot**: 1.34.1
