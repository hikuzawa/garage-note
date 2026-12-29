/// アソシエイトタグ。**ソースコードには含めない。**
///
/// ビルド時に注入する:
/// ```
/// flutter build appbundle --dart-define=AMAZON_ASSOCIATE_TAG=yourtag-22
/// ```
///
/// 未設定（空文字）でもアプリは通常どおり動く。その場合はタグなしの
/// リンクを開くだけで、収益は発生せず「PR」表示も出ない。
const amazonAssociateTag = String.fromEnvironment('AMAZON_ASSOCIATE_TAG');

/// US Amazon Associate tag (optional, injected via `--dart-define=AMAZON_US_ASSOCIATE_TAG=...`).
const amazonUsAssociateTag = String.fromEnvironment('AMAZON_US_ASSOCIATE_TAG');
