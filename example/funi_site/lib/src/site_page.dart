import 'package:funi_ui/funi_ui_material.dart';

import 'counter.dart';
import 'site_config.dart';
import 'site_copy.dart';
import 'site_scope.dart';
import 'site_style.dart';
import 'site_widgets.dart';

/// The widest the content gets.
const siteContentWidth = 1080.0;

/// The frame of a page: the paper, a scrolling column of
/// [siteContentWidth] at most, in the middle.
class SiteFrame extends StatelessWidget {
  /// Creates the frame of [children].
  const SiteFrame({super.key, required this.children});

  /// The content, top to bottom.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: SiteStyle.of(context).paper,
    body: SingleChildScrollView(
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: siteContentWidth),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// The landing page of funi.
class SitePage extends StatelessWidget {
  /// Creates the page.
  const SitePage({super.key});

  @override
  Widget build(BuildContext context) => const SiteFrame(
    children: [
      _Header(),
      _Hero(),
      _HowItWorks(),
      _TryIt(),
      _Features(),
      _Demos(),
      _Questions(),
      SiteFooter(),
    ],
  );
}

/// The language link, at the end.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 20),
    child: Row(children: [Spacer(), LanguageLink()]),
  );
}

/// The wordmark, the heading, what funi is, which renderer shows the page.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final scope = SiteScope.of(context);
    final copy = scope.copy;
    final style = SiteStyle.of(context);
    final html = scope.renderer == SiteRenderer.jaspr;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Wordmark(),
          const SizedBox(height: 28),
          TextColumn(
            child: Semantics(
              headingLevel: 1,
              child: Text(copy.heroTitle, style: style.h1),
            ),
          ),
          const SizedBox(height: 16),
          TextColumn(child: Text(copy.heroText, style: style.lead)),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // In the middle of the first line (16px, 1.6).
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: RendererDot(html ? style.htmlOrange : style.flutterBlue),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      html ? copy.htmlProof : copy.flutterProof,
                      style: style.body,
                    ),
                    TextLink(
                      html ? copy.htmlProofLink : copy.flutterProofLink,
                      html
                          ? scope.config.flutterPageUrl(scope.lang)
                          : scope.config.pageUrl(scope.lang),
                      style: style.label,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Write once, paint with Flutter, serve as html.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final copy = SiteScope.of(context).copy;
    final style = SiteStyle.of(context);
    final dots = [
      [style.flutterBlue, style.htmlOrange],
      [style.flutterBlue],
      [style.htmlOrange],
    ];
    return SiteSection(
      title: copy.howTitle,
      child: ItemGrid(
        children: [
          for (final (index, step) in copy.steps.indexed)
            SiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      for (final color in dots[index]) ...[
                        RendererDot(color),
                        const SizedBox(width: 6),
                      ],
                      const SizedBox(width: 4),
                      Expanded(
                        child: Semantics(
                          headingLevel: 3,
                          child: Text(step.title, style: style.h3),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(step.text, style: style.body),
                  const SizedBox(height: 12),
                  Row(children: [Flexible(child: CodeChip(step.code))]),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The code of the counter, next to the counter.
class _TryIt extends StatelessWidget {
  const _TryIt();

  @override
  Widget build(BuildContext context) {
    final copy = SiteScope.of(context).copy;
    final style = SiteStyle.of(context);
    return SiteSection(
      title: copy.tryTitle,
      child: ItemGrid(
        children: [
          const CodeBlock(counterSource),
          SiteCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(copy.tryText, style: style.body),
                const SizedBox(height: 20),
                const Counter(),
                const SizedBox(height: 20),
                Text(copy.sizeNote, style: style.small),
              ],
            ),
          ),
        ],
        minItemWidth: 400,
      ),
    );
  }
}

/// What funi has.
class _Features extends StatelessWidget {
  const _Features();

  @override
  Widget build(BuildContext context) {
    final copy = SiteScope.of(context).copy;
    final style = SiteStyle.of(context);
    return SiteSection(
      title: copy.featuresTitle,
      child: ItemGrid(
        children: [
          for (final feature in copy.features)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  headingLevel: 3,
                  child: Text(feature.title, style: style.h3),
                ),
                const SizedBox(height: 6),
                Text(feature.text, style: style.body),
              ],
            ),
        ],
      ),
    );
  }
}

/// The demo apps, each in html and in Flutter.
class _Demos extends StatelessWidget {
  const _Demos();

  @override
  Widget build(BuildContext context) {
    final copy = SiteScope.of(context).copy;
    final style = SiteStyle.of(context);
    Widget link(Color color, String label, Uri uri) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          RendererDot(color),
          const SizedBox(width: 8),
          Flexible(child: TextLink(label, uri, style: style.label)),
        ],
      ),
    );
    return SiteSection(
      title: copy.demosTitle,
      text: copy.demosText,
      child: ItemGrid(
        children: [
          for (final (index, demo) in SiteDemo.values.indexed)
            SiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    headingLevel: 3,
                    child: Text(copy.demos[index].title, style: style.h3),
                  ),
                  const SizedBox(height: 6),
                  Text(copy.demos[index].text, style: style.body),
                  const SizedBox(height: 8),
                  link(style.htmlOrange, copy.openHtml, demo.htmlUrl),
                  link(style.flutterBlue, copy.openFlutter, demo.flutterUrl),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The questions and their answers.
class _Questions extends StatelessWidget {
  const _Questions();

  @override
  Widget build(BuildContext context) {
    final copy = SiteScope.of(context).copy;
    final style = SiteStyle.of(context);
    return SiteSection(
      title: copy.questionsTitle,
      child: TextColumn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (:question, :answer) in copy.questions)
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      headingLevel: 3,
                      child: Text(question, style: style.h3),
                    ),
                    const SizedBox(height: 6),
                    Text(answer, style: style.body),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The copyright, the legal notice, the language link.
class SiteFooter extends StatelessWidget {
  /// Creates the footer.
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = SiteScope.of(context);
    final style = SiteStyle.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(),
          const SizedBox(height: 20),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              TextLink('© $siteYear Tekartik', tekartikUrl, style: style.small),
              TextLink(
                scope.copy.legalNotice,
                legalNoticeUrl(scope.lang),
                style: style.small,
              ),
              const LanguageLink(),
            ],
          ),
        ],
      ),
    );
  }
}

/// The 404 page: in both languages, a link home in each.
class SiteNotFoundPage extends StatelessWidget {
  /// Creates the page.
  const SiteNotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final style = SiteStyle.of(context);
    return SiteFrame(
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 48),
          child: Row(children: [Wordmark(size: 64)]),
        ),
        const SizedBox(height: 32),
        for (final copy in [siteCopyEn, siteCopyFr]) ...[
          // The English line is the heading of the page.
          if (copy.lang == SiteLang.en)
            Semantics(
              headingLevel: 1,
              child: Text(copy.notFoundText, style: style.lead),
            )
          else
            Text(copy.notFoundText, style: style.lead),
          const SizedBox(height: 8),
          Row(
            children: [
              TextLink(
                copy.notFoundLink,
                Uri.parse(copy.lang.path.isEmpty ? './' : copy.lang.path),
                style: style.label,
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }
}
