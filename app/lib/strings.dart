import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import 'message.dart';

/// Every text of the app, in English and Arabic, side by side.
class Strings {
  const Strings(this.arabic);

  static Strings of(BuildContext context) => Strings(Localizations.localeOf(context).languageCode == 'ar');

  final bool arabic;
  String _t(String en, String ar) => arabic ? ar : en;

  String get title => _t('Repair Desk', 'مكتب التصليح');
  String get otherLanguage => _t('عربي', 'English');
  String get all => _t('All', 'الكل');
  String get cancel => _t('Cancel', 'إلغاء');
  String get save => _t('Save', 'حفظ');

  // List
  String get noMessages => _t('No messages here.', 'لا توجد رسائل هنا.');
  String get emptyText => _t('(empty message)', '(رسالة فارغة)');
  String get aiReading => _t('The AI is reading this message…', 'الذكاء الاصطناعي يقرأ الرسالة…');
  String get aiFailedShort => _t('Not read by the AI', 'لم يقرأها الذكاء الاصطناعي');
  String get offline =>
      _t('Can\'t reach the server. What you see may be old.', 'لا يمكن الوصول إلى الخادم. قد تكون المعلومات قديمة.');
  String get tryAgain => _t('Try again', 'حاول مرة أخرى');
  String get serverNeeded => _t(
    'Type the address of the computer that runs the backend, for example 192.168.1.20:3000.',
    'اكتب عنوان الكمبيوتر الذي يعمل عليه الخادم، مثلاً 192.168.1.20:3000.',
  );
  String get serverAddress => _t('Server address', 'عنوان الخادم');

  // Message page
  String get customerMessage => _t('Customer message', 'رسالة الزبون');
  String get urgencyTitle => _t('Urgency', 'الأهمية');
  String get statusTitle => _t('Status', 'الحالة');
  String get yourReply => _t('Your reply', 'ردّك');
  String get replyHint => _t('Write your answer to the customer', 'اكتب ردّك للزبون');
  String get replyNote =>
      _t('Written by the AI. Check it before you use it.', 'كتبه الذكاء الاصطناعي. راجعه قبل استخدامه.');
  String get useSuggestion => _t('Back to the AI reply', 'العودة إلى رد الذكاء الاصطناعي');
  String get saveReply => _t('Save reply', 'حفظ الرد');
  String get copy => _t('Copy', 'نسخ');
  String get copied => _t('Reply copied', 'تم نسخ الرد');
  String get saved => _t('Saved', 'تم الحفظ');
  String get notSaved => _t('Not saved. Check the connection.', 'لم يتم الحفظ. تحقق من الاتصال.');
  String get aiFailed => _t(
    'The AI could not read this message. You can still write the reply and change the status.',
    'لم يتمكن الذكاء الاصطناعي من قراءة الرسالة. يمكنك كتابة الرد وتغيير الحالة بنفسك.',
  );
  String get leaveTitle => _t('Leave without saving?', 'الخروج بدون حفظ؟');
  String get leaveText => _t('Your changes to the reply will be lost.', 'ستفقد تعديلاتك على الرد.');
  String get leave => _t('Leave', 'خروج');

  // New message
  String get newMessage => _t('New message', 'رسالة جديدة');
  String get newMessageNote => _t('Try it as if a customer wrote to the shop.', 'جرّبها كأن زبوناً كتب للمحل.');
  String get customerName => _t('Customer name', 'اسم الزبون');
  String get messageText => _t('Message', 'الرسالة');
  String get nameNeeded => _t('Write a name', 'اكتب الاسم');
  String get add => _t('Add message', 'إضافة الرسالة');

  String status(Status status) => switch (status) {
    Status.fresh => _t('New', 'جديدة'),
    Status.inProgress => _t('In progress', 'قيد العمل'),
    Status.done => _t('Done', 'منتهية'),
  };

  String urgency(Urgency urgency) => switch (urgency) {
    Urgency.high => _t('Urgent', 'عاجل'),
    Urgency.normal => _t('Normal', 'عادي'),
    Urgency.low => _t('Low', 'منخفض'),
  };

  String category(String category) => switch (category) {
    'repair' => _t('Repair', 'تصليح'),
    'price' => _t('Price', 'سعر'),
    'sales' => _t('Buying', 'شراء'),
    'complaint' => _t('Complaint', 'شكوى'),
    'thanks' => _t('Thanks', 'شكر'),
    _ => _t('Other', 'أخرى'),
  };

  String summary(Message message) => _t(message.summaryEn, message.summaryAr);
}

final _arabicLetter = RegExp(r'[\u0600-\u06FF]');

/// Arabic text reads from the right, whatever the language of the app is.
TextDirection directionOf(String text) => _arabicLetter.hasMatch(text) ? TextDirection.rtl : TextDirection.ltr;

String formatTime(BuildContext context, DateTime time) =>
    DateFormat.MMMd(Localizations.localeOf(context).languageCode).add_jm().format(time);
