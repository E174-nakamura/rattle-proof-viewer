# EC2 ランブック（ブートストラップまで）

担当: 👤 = 人間、🤖 = Claude Code（EC2 上で動かす）

課金・AWS アカウント設定・認証情報・元に戻せない操作は、すべて人間が行う。

## 1. 立てる前（👤）

- [ ] 料金方式を決める
  - **オンデマンド**: 確実。ブートストラップは途中から再開できないので、こちらが安全
  - **スポット**: 安い。ただし中断されると数時間分がまるごと無駄になる
- [ ] AWS Budgets で請求アラートを設定する（止め忘れの保険）

## 2. インスタンスを立てる（👤）

| 項目 | 値 |
|---|---|
| タイプ | m7i.4xlarge（16 vCPU / 64 GiB）。Intel 第4世代以降なので AVX2 あり |
| OS | Ubuntu 24.04（Bash 4.4+ / coreutils 8.31+ を標準で満たす） |
| ディスク | gp3 100 GB（テスト一式まで流す前提。上流 README の推奨値） |
| セキュリティグループ | SSH（22）を自分の IP からだけ許可。それ以外の受信は開けない |

- [ ] SSH で入れることを確認する
- [ ] Claude Code を入れてログインする
- [ ] このリポジトリを clone できるように GitHub 認証を通す（private の場合）
- [ ] `git clone https://github.com/E174-nakamura/rattle-proof-viewer.git`

## 3. 事前準備（🤖）

```bash
cd rattle-proof-viewer
bash collector/setup.sh 2>&1 | tee setup.log
```

`collector/setup.sh` がやること:

- [ ] 環境チェック（x86-64 / AVX2 / nproc / メモリ / ディスク / Bash / coreutils）
- [ ] gcc・git・tmux などを apt で入れる
- [ ] rustup を入れる
- [ ] Bazelisk を `bazel` という名前で入れる
- [ ] `~/src/rattle` に上流を clone し（読み取り専用）、`rattle/build/rattle` の有無を報告する

🤖 は結果を報告して止まる。**`build/rattle` が既にあれば、ブートストラップは不要。5 に進む。**

## 4. ブートストラップ（👤 GO → 🤖 実行）

- [ ] 👤 開始の GO を出す（12〜16コアで4〜6時間。その間は時間課金がかかる）
- [ ] 🤖 tmux の中で実行し、ログを残す

```bash
tmux new -s bootstrap
cd ~/src/rattle/<bootstrap.sh があるディレクトリ>   # 場所は setup.sh の出力で確認（未確認）
./bootstrap.sh 2>&1 | tee ~/bootstrap.log
# 切り離す: Ctrl-b d  / 戻る: tmux attach -t bootstrap
```

- [ ] 🤖 経過を見る: `tail -f ~/bootstrap.log`、`top`
  - **正常でも1時間くらい何も出力されないことがある。慌てて止めない。**
  - CPU が使われていれば進んでいる

## 5. 終わったら

- [ ] 🤖 最後に表示される sha256 を控え、`docs/STATUS.md` に記録してコミットする
- [ ] 🤖 `bootstrap.log` の末尾を確認し、成功か失敗かを報告する
- [ ] 👤 退避する（どちらか）
  - AMI を作成する
  - `build/rattle` を S3 に退避する（コマンド例。バケット名は自分のものに）

    ```bash
    aws s3 cp ~/src/rattle/rattle/build/rattle s3://<bucket>/rattle/<上流コミット>/rattle
    ```

- [ ] 👤 インスタンスを止める
  - AMI を作ったなら終了（terminate）してよい
  - 停止のままでも **EBS の料金はかかり続ける**

## 次回以降

- AMI から起動するか、S3 から `build/rattle` を戻せば、ブートストラップは不要。
- そのあとは `docs/KICKOFF_PROMPT.md` の Phase 0（出力形式の調査）に進む。通常利用ならもっと小さいインスタンス（メモリ 16 GiB 以上）でよい。
