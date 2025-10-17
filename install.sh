#!/bin/bash

# AWS CLI/Copilot設定移行スクリプト
# 新しいMacでこのスクリプトを実行してください

set -e

echo "========================================="
echo "AWS CLI/Copilot 設定移行スクリプト"
echo "========================================="
echo ""

# 1. AWS CLIのインストール確認
echo "[1/5] AWS CLIのインストール確認..."
if ! command -v aws &> /dev/null; then
    echo "AWS CLIがインストールされていません。"
    echo "インストール方法:"
    echo "  brew install awscli"
    echo ""
    read -p "今すぐインストールしますか? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        brew install awscli
    else
        echo "AWS CLIをインストールしてから再実行してください。"
        exit 1
    fi
else
    echo "✓ AWS CLI $(aws --version) がインストールされています"
fi

# 2. AWS Copilotのインストール確認
echo ""
echo "[2/5] AWS Copilotのインストール確認..."
if ! command -v copilot &> /dev/null; then
    echo "AWS Copilotがインストールされていません。"
    echo "インストール方法:"
    echo "  brew install aws/tap/copilot-cli"
    echo ""
    read -p "今すぐインストールしますか? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        brew tap aws/tap
        brew install aws/tap/copilot-cli
    else
        echo "AWS Copilotは後でインストールできます（スキップ）"
    fi
else
    echo "✓ AWS Copilot $(copilot --version | grep version) がインストールされています"
fi

# 3. .awsディレクトリの作成とバックアップ
echo ""
echo "[3/5] AWS設定ディレクトリの準備..."
if [ -d "$HOME/.aws" ]; then
    echo "既存の~/.aws設定が見つかりました。"
    BACKUP_DIR="$HOME/.aws.backup.$(date +%Y%m%d_%H%M%S)"
    read -p "バックアップを作成して上書きしますか? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        cp -r "$HOME/.aws" "$BACKUP_DIR"
        echo "✓ バックアップを作成しました: $BACKUP_DIR"
    else
        echo "設定ファイルのコピーをスキップします。"
        exit 0
    fi
else
    mkdir -p "$HOME/.aws"
    echo "✓ ~/.awsディレクトリを作成しました"
fi

# 4. 設定ファイルのコピー
echo ""
echo "[4/5] AWS設定ファイルのコピー..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ -f "$SCRIPT_DIR/config" ]; then
    cp "$SCRIPT_DIR/config" "$HOME/.aws/config"
    chmod 600 "$HOME/.aws/config"
    echo "✓ configファイルをコピーしました"
else
    echo "⚠ configファイルが見つかりません"
fi

if [ -f "$SCRIPT_DIR/credentials" ]; then
    cp "$SCRIPT_DIR/credentials" "$HOME/.aws/credentials"
    chmod 600 "$HOME/.aws/credentials"
    echo "✓ credentialsファイルをコピーしました"
else
    echo "⚠ credentialsファイルが見つかりません"
fi

# 5. zsh環境変数の設定
echo ""
echo "[5/5] zsh環境変数の設定..."
if [ -f "$HOME/.zshrc" ]; then
    if ! grep -q "AWS_REGION" "$HOME/.zshrc"; then
        echo "" >> "$HOME/.zshrc"
        echo "# AWS CLI Configuration" >> "$HOME/.zshrc"
        cat "$SCRIPT_DIR/zshrc-aws-config.sh" >> "$HOME/.zshrc"
        echo "✓ ~/.zshrcに環境変数を追加しました"
    else
        echo "✓ ~/.zshrcにAWS設定が既に存在します"
    fi
else
    echo "⚠ ~/.zshrcが見つかりません。手動で環境変数を設定してください。"
fi

# 完了
echo ""
echo "========================================="
echo "✓ 移行が完了しました！"
echo "========================================="
echo ""
echo "次のステップ:"
echo "1. ターミナルを再起動するか、以下を実行してください:"
echo "   source ~/.zshrc"
echo ""
echo "2. AWS CLIの動作確認:"
echo "   aws sts get-caller-identity"
echo ""
echo "3. 設定の確認:"
echo "   aws configure list"
echo "   echo \$AWS_REGION"
echo "   echo \$AWS_PROFILE"
echo ""
