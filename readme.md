# Chowdown

A simple, plaintext recipe database for hackers

Fork of [clarklab/chowdown](https://github.com/clarklab/chowdown), running at [recipes.joshtheblack.com](https://recipes.joshtheblack.com).

# Getting Started

This is a Jekyll build. Make sure you have Jekyll [installed](https://jekyllrb.com/). To install, run this command in the terminal (or iTerm, etc):

```gem install bundler jekyll```

or to check if you've got it installed already:

```jekyll -v```

Clone or download this repo. Navigate to the folder in terminal (or iTerm, etc), and then run:

```jekyll serve```

With default settings, you should be able to view the site locally at `http://127.0.0.1:4000/`

# Running it

This fork runs in Docker: `ghcr.io/joshtheblack/chowdown` holds Ruby and the gems only. Mount the site at `/srv/jekyll` (read-only is fine); Jekyll rebuilds within a second of any change, so a new file in `_recipes/` is live without a restart. Settings can come from `SITE_TITLE`, `SITE_DESCRIPTION`, `SITE_EMAIL`, `SITE_URL`, `SITE_TWITTER_USERNAME` and `SITE_GITHUB_USERNAME` instead of `_config.yml`.

Check recipes before committing:

```
docker run --rm -v "$PWD":/srv/jekyll:ro --entrypoint ruby ghcr.io/joshtheblack/chowdown scripts/check-recipes.rb /srv/jekyll
```

# Recipe format

One Markdown file per recipe in `_recipes/`, named like the title in lowercase with dashes (`breakfast-casserole.md`); the name becomes the URL. The photo goes in `images/` under the same name. `scripts/check-recipes.rb` enforces everything below.

```yaml
---
layout: recipe
title: "Breakfast Casserole"
date: 2026-12-23                  # when it was added; the front page sorts by it
image: breakfast-casserole.jpg    # in images/
imagecredit: https://…            # optional: where the photo came from (camera icon on the photo)
source:                           # optional: shown as "Source: …" under the title
  name: Sam The Cooking Guy
  url: https://…
tags: [breakfast, casserole, make-ahead]   # a list; lowercase-with-dashes
categories: [Breakfast]           # course: Breakfast, Main, Side, Salad, Soup, Bread, Sauce, Dessert, Drink, Snack, Appetizer
cuisine: American                 # optional
diet: [Vegetarian]                # optional: Vegetarian, Vegan, Gluten Free, Dairy Free, Low Sodium, …
yield: 10-12 servings             # free text: "9 rolls", "about 3 cups"
prepTime: 60                      # whole minutes of hands-on work
cookTime: 55                      # whole minutes on the heat or in the oven (0 if none)
restTime: 480                     # optional: unattended time (chill, rise, soak, marinate)
restLabel: Chill                  # optional: what to call restTime (default "Rest")
totalTime: 600                    # optional: only if it isn't prep + cook + rest
nutrition:                        # per serving; all of these are required
  servingSize: 1/12 of the casserole
  estimated: true                 # shows an "Estimated" badge: true unless lab-measured
  calories: 675
  fatContent: 47                  # g
  saturatedFatContent: 18         # g
  cholesterolContent: 333         # mg
  sodiumContent: 1278             # mg
  carbohydrateContent: 32         # g
  fiberContent: 3                 # g
  sugarContent: 7                 # g
  proteinContent: 31              # g
  # optional: transFatContent, unsaturatedFatContent (g)

ingredients:
- "# For the gravy"               # a line starting "# " is a section heading
- 2 lbs breakfast sausage
- 6 tablespoons all-purpose flour
- "# Topping"
- 1 bag (32 oz) frozen tater tots

directions:
- "# Make Ahead (Night Before)"   # headings work here too
- Butter a deep 9x13-inch baking dish.
- "**Make the gravy:** Brown the sausage…"   # quote a line that starts with ** or contains ": "
---

An intro paragraph or two (required). Markdown is fine.

### Notes
* Optional tips, swaps, serving ideas.
```

Recipes with several parts (a sauce, a dough, a crust) use `# ` sections in both lists rather than separate component files. The layout still understands `components:` for anything shared by several recipes, but none are in use.
