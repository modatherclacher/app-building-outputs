import 'package:flutter/material.dart';

import 'models.dart';

enum TemplateLayout { grid, list, booking, menu }

class AppTemplate {
  const AppTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.emoji,
    required this.description,
    required this.seedValue,
    required this.defaultAppName,
    required this.defaultTagline,
    required this.defaultButtonLabel,
    required this.sectionTitle,
    required this.itemActionLabel,
    required this.layout,
    required this.navIcons,
    required this.navLabels,
    required this.starterItems,
  });

  final String id;
  final String name;
  final String category;
  final String emoji;
  final String description;
  final int seedValue;
  final String defaultAppName;
  final String defaultTagline;
  final String defaultButtonLabel;
  final String sectionTitle;
  final String itemActionLabel;
  final TemplateLayout layout;
  final List<IconData> navIcons;
  final List<String> navLabels;
  final List<AppItem> starterItems;
}

const List<String> kTemplateCategories = [
  'الكل',
  'متجر',
  'محتوى',
  'خدمات',
  'إبداع',
];

const List<AppTemplate> kTemplates = [
  AppTemplate(
    id: 'store',
    name: 'متجر إلكتروني',
    category: 'متجر',
    emoji: '🛍️',
    description: 'واجهة متجر بمنتجات مميزة وزر شراء واضح.',
    seedValue: 0xFF5B4BD6,
    defaultAppName: 'متجري',
    defaultTagline: 'منتجات مختارة بعناية تصل إلى بابك',
    defaultButtonLabel: 'تسوّق الآن',
    sectionTitle: 'الأكثر مبيعاً',
    itemActionLabel: 'أضف إلى السلة',
    layout: TemplateLayout.grid,
    navIcons: [
      Icons.storefront_rounded,
      Icons.shopping_bag_outlined,
      Icons.person_outline_rounded,
    ],
    navLabels: ['الرئيسية', 'السلة', 'حسابي'],
    starterItems: [
      AppItem(
        id: 'store-1',
        emoji: '🎧',
        title: 'سماعات لاسلكية',
        subtitle: 'عزل ضجيج وبطارية ٣٠ ساعة',
      ),
      AppItem(
        id: 'store-2',
        emoji: '⌚',
        title: 'ساعة ذكية',
        subtitle: 'متابعة النشاط والنوم',
      ),
      AppItem(
        id: 'store-3',
        emoji: '👜',
        title: 'حقيبة جلدية',
        subtitle: 'تصميم عملي بلمسة أنيقة',
      ),
      AppItem(
        id: 'store-4',
        emoji: '🕯️',
        title: 'شمعة عطرية',
        subtitle: 'رائحة هادئة للمنزل',
      ),
    ],
  ),
  AppTemplate(
    id: 'blog',
    name: 'مدونة شخصية',
    category: 'محتوى',
    emoji: '✍️',
    description: 'قالب أنيق لعرض المقالات والأفكار والقصص.',
    seedValue: 0xFF00696E,
    defaultAppName: 'مدوّنتي',
    defaultTagline: 'أفكار وقصص من الحياة اليومية',
    defaultButtonLabel: 'اقرأ الجديد',
    sectionTitle: 'أحدث المقالات',
    itemActionLabel: 'اقرأ المقال',
    layout: TemplateLayout.list,
    navIcons: [
      Icons.home_rounded,
      Icons.bookmark_border_rounded,
      Icons.person_outline_rounded,
    ],
    navLabels: ['الرئيسية', 'المحفوظات', 'حسابي'],
    starterItems: [
      AppItem(
        id: 'blog-1',
        emoji: '📖',
        title: 'كيف تبدأ عادة القراءة؟',
        subtitle: 'خطوات بسيطة تصنع فرقاً كبيراً',
      ),
      AppItem(
        id: 'blog-2',
        emoji: '🌱',
        title: 'أقل ما يكفي: نحو حياة أخف',
        subtitle: 'أفكار عملية لتبسيط يومك',
      ),
      AppItem(
        id: 'blog-3',
        emoji: '☕',
        title: 'قهوة الصباح مع كتاب',
        subtitle: 'روتين هادئ ليوم أكثر تركيزاً',
      ),
      AppItem(
        id: 'blog-4',
        emoji: '💻',
        title: 'أدواتي المفضلة للعمل',
        subtitle: 'تطبيقات ساعدتني على الإنجاز',
      ),
    ],
  ),
  AppTemplate(
    id: 'booking',
    name: 'حجز مواعيد',
    category: 'خدمات',
    emoji: '📅',
    description: 'اعرض خدماتك ودع العملاء يحجزون بسهولة.',
    seedValue: 0xFF2A5FA8,
    defaultAppName: 'مواعيدي',
    defaultTagline: 'احجز موعدك في دقيقة واحدة',
    defaultButtonLabel: 'احجز موعدك',
    sectionTitle: 'الخدمات المتاحة',
    itemActionLabel: 'احجز الآن',
    layout: TemplateLayout.booking,
    navIcons: [
      Icons.home_rounded,
      Icons.calendar_month_rounded,
      Icons.person_outline_rounded,
    ],
    navLabels: ['الرئيسية', 'مواعيدي', 'حسابي'],
    starterItems: [
      AppItem(
        id: 'booking-1',
        emoji: '💬',
        title: 'استشارة أولية',
        subtitle: '٣٠ دقيقة • عن بُعد',
      ),
      AppItem(
        id: 'booking-2',
        emoji: '🩺',
        title: 'جلسة متابعة',
        subtitle: '٤٥ دقيقة • حضوري',
      ),
      AppItem(
        id: 'booking-3',
        emoji: '📋',
        title: 'مراجعة خطة العمل',
        subtitle: '٦٠ دقيقة • عن بُعد',
      ),
      AppItem(
        id: 'booking-4',
        emoji: '⭐',
        title: 'جلسة استشارية شاملة',
        subtitle: '٩٠ دقيقة • حضوري أو عن بُعد',
      ),
    ],
  ),
  AppTemplate(
    id: 'portfolio',
    name: 'معرض أعمال',
    category: 'إبداع',
    emoji: '🎨',
    description: 'أبرز مشاريعك ومهاراتك ببطاقات بصرية جذابة.',
    seedValue: 0xFF9A4600,
    defaultAppName: 'أعمالي',
    defaultTagline: 'أصمم تجارب رقمية تحكي قصصاً',
    defaultButtonLabel: 'تواصل معي',
    sectionTitle: 'مشاريع مختارة',
    itemActionLabel: 'عرض المشروع',
    layout: TemplateLayout.grid,
    navIcons: [
      Icons.home_rounded,
      Icons.work_outline_rounded,
      Icons.mail_outline_rounded,
    ],
    navLabels: ['الرئيسية', 'الأعمال', 'تواصل'],
    starterItems: [
      AppItem(
        id: 'portfolio-1',
        emoji: '📱',
        title: 'تطبيق بنك رقمي',
        subtitle: 'تصميم واجهات وتجربة استخدام',
      ),
      AppItem(
        id: 'portfolio-2',
        emoji: '🏷️',
        title: 'هوية بصرية لمقهى',
        subtitle: 'شعار وألوان وتطبيقات مطبوعة',
      ),
      AppItem(
        id: 'portfolio-3',
        emoji: '🌐',
        title: 'موقع شركة ناشئة',
        subtitle: 'تصميم متجاوب وسريع',
      ),
      AppItem(
        id: 'portfolio-4',
        emoji: '🎞️',
        title: 'حملة إعلانية',
        subtitle: 'محتوى بصري لمنصات التواصل',
      ),
    ],
  ),
  AppTemplate(
    id: 'restaurant',
    name: 'قائمة مطعم',
    category: 'متجر',
    emoji: '🍽️',
    description: 'قائمة طعام شهية مع طلب سريع وسهل.',
    seedValue: 0xFFB23A2B,
    defaultAppName: 'مطعمي',
    defaultTagline: 'نكهات أصيلة تُحضّر يومياً بحب',
    defaultButtonLabel: 'اطلب الآن',
    sectionTitle: 'الأطباق المميزة',
    itemActionLabel: 'أضف للطلب',
    layout: TemplateLayout.menu,
    navIcons: [
      Icons.home_rounded,
      Icons.restaurant_menu_rounded,
      Icons.shopping_bag_outlined,
    ],
    navLabels: ['الرئيسية', 'القائمة', 'طلباتي'],
    starterItems: [
      AppItem(
        id: 'restaurant-1',
        emoji: '🥘',
        title: 'كبسة لحم',
        subtitle: 'أرز بسمتي ولحم طازج • ٤٥ ر.س',
      ),
      AppItem(
        id: 'restaurant-2',
        emoji: '🍕',
        title: 'بيتزا خضار',
        subtitle: 'عجينة رقيقة وجبنة موزاريلا • ٣٥ ر.س',
      ),
      AppItem(
        id: 'restaurant-3',
        emoji: '🥗',
        title: 'سلطة أفوكادو',
        subtitle: 'خضار موسمية وصوص الليمون • ٢٢ ر.س',
      ),
      AppItem(
        id: 'restaurant-4',
        emoji: '🍰',
        title: 'تشيز كيك',
        subtitle: 'قطع التوت الطازج • ٢٥ ر.س',
      ),
    ],
  ),
  AppTemplate(
    id: 'event',
    name: 'فعالية ومؤتمر',
    category: 'خدمات',
    emoji: '🎤',
    description: 'جدول الجلسات والمتحدثين في تصميم واحد.',
    seedValue: 0xFF3B6939,
    defaultAppName: 'قمة المبدعين',
    defaultTagline: 'يوم واحد، أفكار بلا حدود',
    defaultButtonLabel: 'سجّل الآن',
    sectionTitle: 'جلسات اليوم',
    itemActionLabel: 'أضف للجدول',
    layout: TemplateLayout.booking,
    navIcons: [
      Icons.home_rounded,
      Icons.event_note_rounded,
      Icons.person_outline_rounded,
    ],
    navLabels: ['الرئيسية', 'الجدول', 'حسابي'],
    starterItems: [
      AppItem(
        id: 'event-1',
        emoji: '🚀',
        title: 'الافتتاح: لماذا الآن؟',
        subtitle: '١٠:٠٠ ص • المسرح الرئيسي',
      ),
      AppItem(
        id: 'event-2',
        emoji: '🎨',
        title: 'تصميم يلامس المشاعر',
        subtitle: '١١:٣٠ ص • قاعة الإبداع',
      ),
      AppItem(
        id: 'event-3',
        emoji: '💡',
        title: 'من فكرة إلى منتج',
        subtitle: '١:٠٠ م • قاعة الابتكار',
      ),
      AppItem(
        id: 'event-4',
        emoji: '🤝',
        title: 'جلسة تواصل وقهوة',
        subtitle: '٣:٠٠ م • الردهة الرئيسية',
      ),
    ],
  ),
];

AppTemplate templateById(String id) {
  for (final template in kTemplates) {
    if (template.id == id) return template;
  }
  return kTemplates.first;
}
