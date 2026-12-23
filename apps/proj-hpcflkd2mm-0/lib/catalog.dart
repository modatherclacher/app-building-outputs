import 'models.dart';

class PageCatalog {
  PageCatalog._();

  static const List<String> quickLinkIds = [
    'orbit-daily',
    'pixel-press',
    'wander-notes',
    'kitchen-lab',
  ];

  static const List<String> featuredIds = [
    'orbit-daily',
    'pixel-press',
    'dev-weekly',
  ];

  static const List<String> topics = [
    'Design',
    'Food',
    'Travel',
    'Technology',
    'Culture',
    'Safety',
  ];

  static const List<WebPage> pages = [
    WebPage(
      id: 'orbit-daily',
      siteName: 'Orbit Daily',
      domain: 'orbitdaily.example',
      path: '/today',
      category: 'Morning Brief',
      title: 'Five small habits for a calmer digital day',
      summary:
          'A gentler start to your screen time, without deleting every app or moving to a cabin.',
      emoji: '🌿',
      tone: 0,
      readMinutes: 4,
      publishedLabel: 'Today',
      keywords: [
        'calm',
        'habits',
        'digital',
        'wellbeing',
        'morning',
        'screen time',
        'focus',
        'phone',
      ],
      quickLink: true,
      quickLabel: 'Calmer digital day',
      featured: true,
      adsOnLoad: 5,
      trackersOnLoad: 4,
      relatedIds: ['dev-weekly', 'pixel-press'],
      blocks: [
        ParagraphBlock(
          'Most advice about screen time begins with subtraction. Delete this, mute that, throw the phone into the sea. The trouble is that a quieter digital day is rarely built from dramatic gestures. It comes from a handful of small choices that make distraction a little less convenient and attention a little easier to give.',
        ),
        HeadingBlock('Start with one clear boundary'),
        ParagraphBlock(
          'Pick a single moment in your day that belongs to something else: breakfast, the first ten minutes after waking, or the walk home. Protect only that moment for a week. One boundary is easy to remember and much easier to keep than a dozen strict rules.',
        ),
        BulletsBlock([
          'Keep your phone out of reach for the first twenty minutes of the day.',
          'Turn off notifications from anything that is not a person you know.',
          'Charge your phone outside the bedroom and use a simple alarm clock instead.',
        ]),
        CalloutBlock(
          emoji: '💡',
          title: 'Try this today',
          text:
              'Choose one app that usually pulls you in and move it off your first home screen. If you still want it, you will find it. If you do not, you just saved yourself a small argument.',
        ),
        HeadingBlock('Make the quiet choice easier'),
        ParagraphBlock(
          'A calm phone is not an empty phone. Keep the tools you love, the photos that make you smile, and the people who matter. Then arrange everything else a step or two away. That little pause is often all you need to ask yourself whether this is really where you want to be.',
        ),
        QuoteBlock(
          text: 'Attention is the beginning of devotion.',
          attribution: 'Mary Oliver',
        ),
        ParagraphBlock(
          'Tomorrow morning, try just one of these habits. Small, repeatable choices are the ones that stay.',
        ),
      ],
    ),
    WebPage(
      id: 'pixel-press',
      siteName: 'Pixel Press',
      domain: 'pixelpress.example',
      path: '/guides/home-screen',
      category: 'Design',
      title: 'Designing a home screen you will actually use',
      summary:
          'A practical guide to arranging apps, widgets, and empty space so your phone feels lighter.',
      emoji: '🎨',
      tone: 1,
      readMinutes: 5,
      publishedLabel: 'Dec 21',
      keywords: [
        'design',
        'home screen',
        'apps',
        'layout',
        'phone',
        'minimal',
        'ui',
        'widgets',
      ],
      quickLink: true,
      quickLabel: 'Home screen guide',
      featured: true,
      adsOnLoad: 6,
      trackersOnLoad: 5,
      relatedIds: ['dev-weekly', 'orbit-daily'],
      blocks: [
        ParagraphBlock(
          'Your home screen is the first thing you see dozens of times a day. It deserves more thought than a random spill of icons, but it does not need to become a design project. A few sensible decisions can turn it from a wall of notifications into a place that feels calm and clear.',
        ),
        HeadingBlock('Begin with your thumb'),
        ParagraphBlock(
          'Hold your phone in one hand and notice the arc your thumb can reach without stretching. Put the small set of apps you open every day inside that arc, and let everything else move to the second screen. Favorites can live in the dock, and the app you open once a week can live one swipe away.',
        ),
        BulletsBlock([
          'Limit the dock to four apps you use every day.',
          'Group errands and bills into one folder instead of scattering them.',
          'Leave the bottom corners empty if that keeps you from tapping by accident.',
        ]),
        CalloutBlock(
          emoji: '🎯',
          title: 'One folder rule',
          text:
              'If you cannot name what belongs in a folder, it is not a folder yet. Name it first, then add only the apps that fit.',
        ),
        HeadingBlock('Leave room to breathe'),
        ParagraphBlock(
          'Empty space is not wasted space. A simple photo, a clock that shows only the time, or one quiet widget can give your eyes somewhere to rest. Choose one large element for the top half of the screen and let the rest of the layout support it.',
        ),
        HeadingBlock('Test it for a week'),
        ParagraphBlock(
          'Novelty fades quickly, so give a new layout seven days before you change it again. Notice which icons you still reach for and which ones you have stopped seeing. A good home screen is not the most beautiful one on the internet. It is the one that helps you get on with your day.',
        ),
      ],
    ),
    WebPage(
      id: 'wander-notes',
      siteName: 'Wander Notes',
      domain: 'wandernotes.example',
      path: '/lisbon',
      category: 'Travel',
      title: 'A slow weekend in Lisbon',
      summary:
          "Trams, tiled walls, and long lunches: an unhurried route through the city's seven hills.",
      emoji: '🧭',
      tone: 2,
      readMinutes: 6,
      publishedLabel: 'Dec 20',
      keywords: [
        'travel',
        'lisbon',
        'portugal',
        'weekend',
        'city',
        'walk',
        'slow',
        'tram',
      ],
      quickLink: true,
      quickLabel: 'Slow weekend in Lisbon',
      adsOnLoad: 4,
      trackersOnLoad: 3,
      relatedIds: ['kitchen-lab', 'orbit-daily'],
      blocks: [
        ParagraphBlock(
          'Lisbon rewards wandering more than planning. The streets tilt and turn, trams rattle past tiled façades, and somewhere around every corner there is a small bakery with a queue of regulars. This is a weekend for slow mornings, long lunches, and leaving the map in your pocket.',
        ),
        HeadingBlock('Saturday morning: Alfama without a plan'),
        ParagraphBlock(
          'Start early in Alfama, before the tour groups arrive and while the air is still cool. Climb slowly, follow any staircase that looks interesting, and stop whenever a doorway or a view asks you to. The neighborhood is small enough that getting lost costs you ten minutes and usually rewards you with something better.',
        ),
        BulletsBlock([
          'Ride the 28 tram early or late. The middle of the day is standing room only.',
          'Look up at the azulejo tiles above street level, where fewer people think to check.',
          'Stop for a coffee at a counter, standing up, the way locals do.',
        ]),
        CalloutBlock(
          emoji: '🥧',
          title: 'A small ritual',
          text:
              'Order a pastel de nata while it is still warm and add a dusting of cinnamon. Sit down if you can. The extra minute is part of the recipe.',
        ),
        HeadingBlock('Sunday: ferry to Cacilhas'),
        ParagraphBlock(
          "Take the ferry from Cais do Sodré across the river. The ride takes about ten minutes and gives you the best view of the city's hills without climbing a single one. On the other side, find a table by the water, order grilled fish, and watch the ferries come and go.",
        ),
        ParagraphBlock(
          'Come back for sunset at a miradouro, one of the many lookout points around the city. Bring a light layer for the evening breeze and leave your schedule behind. Lisbon is at its best when you give it room to surprise you.',
        ),
      ],
    ),
    WebPage(
      id: 'kitchen-lab',
      siteName: 'Kitchen Lab',
      domain: 'kitchenlab.example',
      path: '/noodles',
      category: 'Food',
      title: 'Weeknight noodles in fifteen minutes',
      summary:
          'A pantry-friendly bowl with crisp greens, a savoury sauce, and almost no washing up.',
      emoji: '🍜',
      tone: 0,
      readMinutes: 3,
      publishedLabel: 'Dec 19',
      keywords: [
        'food',
        'noodles',
        'recipe',
        'dinner',
        'quick',
        'vegetarian',
        '15 minutes',
        'cooking',
      ],
      quickLink: true,
      quickLabel: '15-minute noodles',
      adsOnLoad: 3,
      trackersOnLoad: 2,
      relatedIds: ['wander-notes', 'orbit-daily'],
      blocks: [
        ParagraphBlock(
          'A good weeknight dinner should be faster than deciding what to order. These noodles come together in the time it takes the kettle to boil, using ingredients that keep well in a cupboard and a crisper drawer. The sauce is sharp, a little sweet, and clingy enough to coat every strand.',
        ),
        HeadingBlock('What you need'),
        BulletsBlock([
          'Two bundles of wheat noodles, or any noodle you keep on hand.',
          'A big handful of greens: spinach, bok choy, or shredded cabbage.',
          'Two spring onions, sliced, plus a clove of garlic if you have one.',
          'For the sauce: two spoons of soy sauce, one of vinegar, a spoon of sesame paste or peanut butter, and a pinch of sugar.',
        ]),
        CalloutBlock(
          emoji: '🥢',
          title: 'Make it yours',
          text:
              'Add a fried egg, a handful of peanuts, or leftover roast vegetables. The sauce is forgiving, and the method stays the same.',
        ),
        HeadingBlock('The method'),
        ParagraphBlock(
          'Boil the noodles until just tender, then drain them, saving a splash of the cooking water. In the same pot, warm a little oil and soften the spring onion for thirty seconds. Add the greens and let them wilt while you whisk the sauce with a few spoons of the noodle water.',
        ),
        ParagraphBlock(
          'Return the noodles to the pot, pour over the sauce, and toss over low heat until glossy. Taste, adjust with a squeeze of lime or a splash more soy, and serve straight away in the pot you cooked it in. One pot, fifteen minutes, no performance required.',
        ),
      ],
    ),
    WebPage(
      id: 'dev-weekly',
      siteName: 'Dev Weekly',
      domain: 'devweekly.example',
      path: '/small-apps',
      category: 'Technology',
      title: 'Why small apps feel faster',
      summary:
          'Speed is less about raw power and more about removing the steps between you and what you need.',
      emoji: '💻',
      tone: 1,
      readMinutes: 5,
      publishedLabel: 'Dec 18',
      keywords: [
        'technology',
        'apps',
        'speed',
        'fast',
        'software',
        'design',
        'performance',
        'simple',
      ],
      featured: true,
      adsOnLoad: 6,
      trackersOnLoad: 6,
      relatedIds: ['pixel-press', 'orbit-daily'],
      blocks: [
        ParagraphBlock(
          'When people say an app feels fast, they are rarely talking about benchmarks. They mean that the screen appeared when they expected it, the button did what it promised, and nothing made them wait for a reason they could not see. Speed is a feeling created by removing friction.',
        ),
        HeadingBlock('Every extra step has a cost'),
        ParagraphBlock(
          'A loading spinner, a confirmation prompt, a menu hidden behind an unlabeled icon: each one asks for a little patience. None is fatal on its own. Together they add up to an experience that feels heavy, even when the code underneath is efficient.',
        ),
        BulletsBlock([
          'Show something useful immediately, even if the rest is still arriving.',
          'Keep the main action visible and give it a clear, plain name.',
          'Remember what the person just did so they do not have to repeat it.',
        ]),
        CalloutBlock(
          emoji: '⚡',
          title: 'The three second rule',
          text:
              'If a person cannot tell what to do next within a few seconds of opening a screen, the layout is doing too much. Remove one thing and try again.',
        ),
        HeadingBlock('Build for the second visit'),
        ParagraphBlock(
          'The first launch has to explain itself. Every visit after that should feel like returning to a room you already know. Put the things people came back for at the top, keep their place, and let the interface get quieter as they grow familiar with it.',
        ),
        ParagraphBlock(
          'Fast does not mean rushed. A small app can still be warm, careful, and full of character. It simply respects the fact that the person using it has somewhere else to be.',
        ),
      ],
    ),
    WebPage(
      id: 'open-shelf',
      siteName: 'Open Shelf',
      domain: 'openshelf.example',
      path: '/lists/commute',
      category: 'Culture',
      title: 'Seven short books for a long commute',
      summary:
          'Small books with big afterlives, picked for a crowded train and a wandering mind.',
      emoji: '📚',
      tone: 2,
      readMinutes: 4,
      publishedLabel: 'Dec 17',
      keywords: [
        'books',
        'reading',
        'culture',
        'commute',
        'short',
        'novels',
        'list',
      ],
      adsOnLoad: 2,
      trackersOnLoad: 2,
      relatedIds: ['wander-notes', 'kitchen-lab'],
      blocks: [
        ParagraphBlock(
          'A commute is a strange reading room: noisy, stop-start, and easy to abandon. The books that survive it tend to be short, vivid, and willing to pull you in within a page or two. These seven have earned their place in coat pockets.',
        ),
        HeadingBlock('Stories that fit in a pocket'),
        BulletsBlock([
          'The Little Prince by Antoine de Saint-Exupéry. A small pilot, a smaller planet, and a fox who explains what matters.',
          'Convenience Store Woman by Sayaka Murata. A sharp, funny novel about fitting in and refusing to.',
          'The Old Man and the Sea by Ernest Hemingway. A boat, a fish, and a voice that never wastes a word.',
          'Passing by Nella Larsen. A tense, elegant story of friendship and identity that can be read in an evening.',
          'The Employees by Olga Ravn. A strange workplace onboard a spaceship, told through fragments that linger.',
          'Small Things Like These by Claire Keegan. Quiet moral courage in a small Irish town, told with great care.',
          'The Sense of an Ending by Julian Barnes. A compact look at memory and how neatly we edit our own stories.',
        ]),
        CalloutBlock(
          emoji: '📖',
          title: 'Reading on the move',
          text:
              'Keep a pencil or a notes app nearby. A single line jotted down at the station can bring a whole chapter back later.',
        ),
        ParagraphBlock(
          'You do not need to finish every book you start on a train. Some are for the ride home, and some are for the next one. Let the short ones be short, and let the good ones follow you off the platform.',
        ),
      ],
    ),
    WebPage(
      id: 'field-guide',
      siteName: 'Field Guide',
      domain: 'fieldguide.example',
      path: '/popups',
      category: 'Safety',
      title: 'How to spot a pushy pop-up',
      summary:
          'Three tells that a window wants more than your attention, and how to close it without a second thought.',
      emoji: '🛡️',
      tone: 1,
      readMinutes: 4,
      publishedLabel: 'Dec 16',
      keywords: [
        'safety',
        'popups',
        'pop-ups',
        'scams',
        'privacy',
        'security',
        'ads',
        'block',
      ],
      adsOnLoad: 4,
      trackersOnLoad: 3,
      relatedIds: ['orbit-daily', 'dev-weekly'],
      blocks: [
        ParagraphBlock(
          'Pushy pop-ups share a family resemblance. They hurry you, they flatter you, or they pretend to be something official. Once you know the pattern, you can close the window in half a second and get back to what you were doing.',
        ),
        HeadingBlock('Three common tells'),
        BulletsBlock([
          'A countdown that starts again every time you reload the page.',
          'A warning that your device is at risk, usually with a large red button.',
          'A prize or exclusive offer that asks for payment before it explains itself.',
        ]),
        CalloutBlock(
          emoji: '🧭',
          title: 'A calm rule of thumb',
          text:
              'If a window rushes you, it is not on your side. Close it. Nothing urgent disappears because you took a breath.',
        ),
        HeadingBlock('See it for yourself'),
        ParagraphBlock(
          'The button below behaves like a pushy partner offer. With pop-up blocking on, FastBrowser stops it before a new tab can appear. Turn pop-up blocking off in the protection report and try again to see the difference.',
        ),
        PopupDemoBlock(label: 'Open partner offer'),
        ParagraphBlock(
          'Blocking pop-ups does not mean missing out. Real links still work when you choose them, and pages you open yourself stay one tap away. The blocker only steps in when a page tries to open something you did not ask for.',
        ),
      ],
    ),
    WebPage(
      id: 'partner-offer',
      siteName: 'Meadow & Co.',
      domain: 'offers.example',
      path: '/welcome',
      category: 'Partner offer',
      title: 'A slower morning starts here',
      summary: 'A sponsored pause from our partner, Meadow & Co.',
      emoji: '🎁',
      tone: 2,
      readMinutes: 1,
      publishedLabel: 'Sponsored',
      hidden: true,
      isPromotion: true,
      adsOnLoad: 4,
      trackersOnLoad: 3,
      blocks: [
        ParagraphBlock(
          'This is a sample partner page, included so you can see how FastBrowser handles pop-ups and sponsored content. Meadow & Co. is a fictional shop created for this demo.',
        ),
        HeadingBlock('Three things for an unhurried start'),
        BulletsBlock([
          'A stoneware tea set for the first cup of the day.',
          'A linen tray for keys, glasses, and the small things that go missing.',
          'A weekend puzzle box for the table by the window.',
        ]),
        CalloutBlock(
          emoji: '🛍️',
          title: 'About this page',
          text:
              "No orders are taken and no payment details are collected. If you reached this page without asking for it, FastBrowser's pop-up blocker was probably switched off.",
        ),
        ParagraphBlock(
          'Close this tab whenever you are ready, or open the protection report from the browser menu to turn pop-up blocking back on.',
        ),
      ],
    ),
  ];

  static WebPage? byId(String id) {
    for (final page in pages) {
      if (page.id == id) return page;
    }
    return null;
  }

  static List<WebPage> pagesFor(Iterable<String> ids) {
    final result = <WebPage>[];
    for (final id in ids) {
      final page = byId(id);
      if (page != null) result.add(page);
    }
    return result;
  }

  static WebPage? findByHostPath(String host, String path) {
    final normalizedHost = host.toLowerCase().replaceFirst(
          RegExp(r'^www\.'),
          '',
        );
    final normalizedPath = _normalizePath(path);
    for (final page in pages) {
      if (page.domain == normalizedHost && page.path == normalizedPath) {
        return page;
      }
    }
    return null;
  }

  static WebPage? defaultForHost(String host) {
    final normalizedHost = host.toLowerCase().replaceFirst(
          RegExp(r'^www\.'),
          '',
        );
    for (final page in pages) {
      if (page.domain == normalizedHost) return page;
    }
    return null;
  }

  static String displayAddressFor(String host, String path) {
    final normalizedHost = host.toLowerCase().replaceFirst(
          RegExp(r'^www\.'),
          '',
        );
    final normalizedPath = _normalizePath(path);
    if (normalizedPath == '/') return normalizedHost;
    return '$normalizedHost$normalizedPath';
  }

  static String _normalizePath(String path) {
    var result = path.trim();
    if (result.isEmpty) return '/';
    if (!result.startsWith('/')) result = '/$result';
    while (result.length > 1 && result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }

  static String titleFor(Destination destination) {
    return switch (destination) {
      HomeDestination() => 'New tab',
      SearchDestination(:final query) => 'Search: $query',
      ArticleDestination(:final pageId) =>
        byId(pageId)?.title ?? 'Page not available',
    };
  }

  static String addressFor(Destination destination) {
    return switch (destination) {
      HomeDestination() => '',
      SearchDestination(:final query) => query,
      ArticleDestination(:final pageId) => byId(pageId)?.displayAddress ?? '',
    };
  }

  static List<WebPage> search(String query) {
    final cleaned = query.trim().toLowerCase();
    if (cleaned.isEmpty) return const [];
    final terms =
        cleaned.split(RegExp(r'\s+')).where((term) => term.isNotEmpty).toList();

    final scored = <({WebPage page, int score})>[];
    for (final page in pages) {
      if (page.hidden) continue;
      final title = page.title.toLowerCase();
      final site = page.siteName.toLowerCase();
      final category = page.category.toLowerCase();
      final summary = page.summary.toLowerCase();
      final keywords = page.keywords.map((k) => k.toLowerCase()).toList();

      var total = 0;
      var matchesAll = true;
      for (final term in terms) {
        var termScore = 0;
        if (title.contains(term)) termScore += 8;
        if (keywords.contains(term)) {
          termScore += 6;
        } else if (keywords.any((k) => k.contains(term))) {
          termScore += 3;
        }
        if (site.contains(term)) termScore += 4;
        if (category.contains(term)) termScore += 3;
        if (summary.contains(term)) termScore += 1;
        if (termScore == 0) {
          matchesAll = false;
          break;
        }
        total += termScore;
      }
      if (matchesAll && total > 0) {
        scored.add((page: page, score: total));
      }
    }

    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return a.page.title.compareTo(b.page.title);
    });
    return [for (final item in scored) item.page];
  }
}
