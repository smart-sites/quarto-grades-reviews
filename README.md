# Grades.com Reviews extension for Quarto

Show your Google reviews and reviews from other sites on a Quarto website, blog or HTML document with a
[Grades.com](https://www.grades.com) review widget. Add one shortcode to a page and new reviews appear on their own,
with no re-render.

The shortcode writes one empty element and adds the Grades.com script once per page; the script fills the element.
It applies to HTML output. Other formats (PDF, Word and so on) get nothing in its place.

## Layouts

Choose the design in Grades.com; the shortcode shows whichever one you pick:

- Rating badge
- Review button
- Carousel
- Grid
- List with replies
- Spotlight quote
- Floating badge

See them all at [grades.com/widgets](https://www.grades.com/widgets).

## Requirements

- Quarto 1.4 or later
- A Grades.com plan with Review Widgets (Starter and up; new accounts get a 14-day free trial)

## Installing

```bash
quarto add smart-sites/quarto-grades-reviews
```

This installs the extension under the `_extensions` subdirectory. If you use version control, check in this
directory.

## Get your widget code

1. In Grades.com, open [my.grades.com > Review Widgets](https://my.grades.com/review-widgets).
2. Choose a design, adjust it and save it.
3. Copy the widget id from the embed code (`data-widget-id="..."`).

## Using

Show a saved widget:

```markdown
{{< grades-reviews YOUR_WIDGET_ID >}}
```

If your embed code has a publishable key (`data-key="gk_pub_..."`) instead of a widget id, give the layout and the
key. Any other setting in the embed code can be given too, without the `data-` prefix:

```markdown
{{< grades-reviews type=carousel key=gk_pub_... theme=dark >}}
{{< grades-reviews type=grid key=gk_pub_... show-rating-word=true >}}
```

The rating pill sits inside a line of text:

```markdown
Rated {{< grades-reviews type=pill key=gk_pub_... >}} by our customers.
```

| Argument | What it does |
| --- | --- |
| first word, or `widget=` | The saved widget id from Grades.com. Shows the widget with all its saved settings. |
| `key=` | A publishable website key, for a widget described by `type` and settings. |
| `type=` | The layout, such as `carousel`, `grid`, `list`, `badge` or `pill`. Defaults to `saved` with a widget id and `carousel` with a key. |
| anything else | Becomes a `data-` setting of the widget, such as `theme=dark`. |

A shortcode with neither a widget id nor a key shows a clear message in the page and in the render log instead of
leaving an empty space.

## Example

Here is the source code for a minimal example: [example.qmd](example.qmd).

## Privacy and security

The extension needs no API key. A widget id or a publishable key only reads public reviews. Only `data-` attributes
are written, and their values are escaped. The visitor's browser loads the widget from app.grades.com; if your site
uses a Content-Security-Policy, allow `script-src https://app.grades.com` and `frame-src https://app.grades.com`.

## Support

- Widgets: [grades.com/widgets](https://www.grades.com/widgets)
- Help: support@grades.com
- Bugs: [GitHub issues](https://github.com/smart-sites/quarto-grades-reviews/issues)

## License

MIT; see `LICENSE`. The widget loaded from app.grades.com is part of the Grades.com service and is covered by the
[Grades.com Terms](https://www.grades.com/terms), not by this license.
