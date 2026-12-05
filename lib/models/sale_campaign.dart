// sale_campaign.dart — 2026年末年始 iOS限定 期間限定セールの設定
//
// 【背景】第一弾の売れ行きが芳しくないため、年末年始の需要期に合わせて
//   新規ユーザー向けの期間限定割引を実施する。
//
// 【対象】iOSのみ(Androidは対象外)。
//   理由: Google Playは「特典(オファー)」を複数並存できるため、既存の
//   7日間無料トライアルを維持したまま別途セール特典を追加できる可能性が高いが、
//   Apple(App Store Connect)は「Introductory Offer」を1商品につき
//   同時に1つしか保持できない仕様のため、既存の無料トライアルと
//   今回のセール価格を両立できない。そのためiOS側は、セール期間中だけ
//   App Store Connectの「Introductory Offer」を既存の「7日間無料トライアル」
//   から「期間限定の割引価格スタート(Pay As You Go)」に一時的に差し替える
//   運用とし、Androidはこれまで通り7日間無料トライアルを維持する。
//
// 【割引内容(ユーザー合意済み: 35%/45%オフ)】
//   月額プレミアム  : 35%オフ(¥1,200 → ¥780)
//   3か月集中パック: 45%オフ(¥2,600 → ¥1,430)
//
// 【割引の継続期間】
//   Appleの「Pay As You Go」タイプのIntroductory Offerは適用できる期間に
//   上限があり(標準期間の最大12か月分)、技術的に「無期限の割引」は
//   作成できない。そのため「セール期間中に新規加入したユーザーは、
//   加入から12か月間は割引価格が継続し、その後は自動的に通常料金に戻る」
//   という仕様で運用する(= 実質的に「ずっと割引」に最も近い形)。
//   既存の¥1,200/¥2,600契約者の価格には一切影響しない。
//
// 【重要】ここで定義している日付・価格は「アプリ内の表示用」。
//   実際に適用される割引・期間は、App Store Connect側で設定した
//   Introductory Offerの内容が正となる。変更する際は、この定数と
//   App Store Connect側の設定の両方を必ず同時に更新すること
//   (ズレるとストア表示とアプリ内表示が食い違ってしまう)。
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'plan.dart';

class SaleCampaign {
  SaleCampaign._();

  /// セール開始(JST 2026/12/10 0:00 = UTC 2026/12/09 15:00)
  static final DateTime startAtUtc = DateTime.utc(2026, 12, 9, 15, 0);

  /// セール終了(JST 2027/1/2 24:00 = JST 2027/1/3 0:00 = UTC 2027/1/2 15:00)
  static final DateTime endAtUtc = DateTime.utc(2027, 1, 2, 15, 0);

  /// 表示用の開始日・終了日ラベル(JST基準)。
  static const String startLabel = '12/10';
  static const String endLabel = '1/2';

  /// 割引の継続条件を説明する文言(Appleの技術上限に基づく)。
  static const String durationNote = '加入から12か月間限定価格(以降は通常料金に戻ります)';

  /// セール開始前の事前告知キャッチコピー。
  static const String campaignName = '年末年始応援企画';

  /// 対象プランごとの割引率。
  static const Map<PlanTier, int> discountPercent = {
    PlanTier.premium: 35,
    PlanTier.intensivePack: 45,
  };

  /// 対象プランごとのセール価格(表示用)。
  static const Map<PlanTier, String> salePriceLabel = {
    PlanTier.premium: '¥780',
    PlanTier.intensivePack: '¥1,430',
  };

  /// 今がセール期間内かどうか(プラットフォーム判定を含まない日付のみの判定)。
  /// [now] を渡すとその時刻で判定する(テスト用)。
  static bool isWithinPeriod([DateTime? now]) {
    final n = (now ?? DateTime.now()).toUtc();
    return n.isAfter(startAtUtc) && n.isBefore(endAtUtc);
  }

  /// このセールを表示・適用すべきかどうか(iOS限定 + 期間内)。
  /// Web版プレビューやAndroidでは常にfalse。
  static bool get isActive {
    if (kIsWeb) return false;
    if (!Platform.isIOS) return false;
    return isWithinPeriod();
  }

  /// セール開始前の事前告知を表示すべきかどうか(iOS限定)。
  /// [isActive]とは排他(セール開始後は告知ではなく実際の割引表示に切り替わる)。
  /// [now] を渡すとその時刻で判定する(テスト用)。
  static bool isUpcoming([DateTime? now]) {
    if (kIsWeb) return false;
    if (!Platform.isIOS) return false;
    final n = (now ?? DateTime.now()).toUtc();
    return n.isBefore(startAtUtc);
  }

  /// 指定プランがセール対象かどうか。
  static bool hasDiscount(PlanTier tier) => discountPercent.containsKey(tier);
}
