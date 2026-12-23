# Jaylen Santos personal website (Quarto)

## What's in this folder

| File | What it is |
|---|---|
| `index.qmd` | Home page: hero, About, Research, Contact |
| `publications.qmd` | Publications list. Lines with a `CHECK` note still need real titles or DOIs |
| `blog.qmd` | Blog page. It lists everything in the `posts` folder automatically |
| `posts/` | One folder per blog post, each with an `index.qmd` inside |
| `_new-post-template.qmd` | Copy this file to start a new post |
| `_blog-tools.R` | Helpers to turn a Word document into a post and publish in one step |
| `_quarto.yml` | Site settings: menu bar, links, site address |
| `styles.scss` | Colors and fonts |
| `images/` | Your headshot (`headshot.jpg`). Replace it with another square photo of the same name to change it |

## One-time setup (about 30 minutes)

**1. Install the tools.** You need RStudio (recent versions include Quarto) and Git. To check for Git on a Mac, open Terminal and type `git --version`. If Git isn't installed, your Mac will offer to install it.

**2. Rename the folder** to `YOUR-GITHUB-USERNAME.github.io`, for example `jaysantos.github.io`. This name is what makes your site live at `https://jaysantos.github.io`.

**3. Open it in RStudio:** File > New Project > Existing Directory, then choose the folder.

**4. Preview the site.** In RStudio's **Terminal** tab (not the Console), type:

    quarto preview

A browser tab opens with your site. It refreshes every time you save a file. Draft posts show up in the preview only.

**5. Create a free GitHub account** at github.com if you don't have one.

**6. Connect the folder to GitHub.** Run these lines in RStudio's **Console** one at a time:

    install.packages(c("usethis", "gitcreds"))
    usethis::use_git()              # say yes to the commit, and let RStudio restart
    usethis::create_github_token()  # opens GitHub; click "Generate token" and copy it
    gitcreds::gitcreds_set()        # paste the token when asked
    usethis::use_github()           # creates the repository on GitHub

**7. Put the site online.** In the **Terminal** tab:

    quarto publish gh-pages

Answer `Y`. After a minute or two, your site is live at `https://YOUR-GITHUB-USERNAME.github.io`.

**8. Finish the settings.** In `_quarto.yml`, uncomment `site-url` and fill in your address. Turn on the email, Scholar, LinkedIn and RSS links too. Then run `quarto publish gh-pages` again.

## Writing a blog post

### Option 1: write it in Word (easiest)

1. Write your post in Word like any document. Headings, bold, lists, links and pictures all carry over. Save it as a .docx.
2. In RStudio's **Console**, run:

       source("_blog-tools.R")
       post_from_word("~/Documents/my-post.docx",
                      title = "Your post title",
                      description = "One sentence that shows on the blog page.",
                      categories = "Research")

   Categories can be "Research", "Academia", "Life", or several, like c("Life", "Academia").
   This makes the post folder, copies in your pictures, and opens the post so you can check it.
3. Look at it with `quarto preview` (in the **Terminal**). Fix anything small right in RStudio.
4. Put it online and back up your files in one step (back in the **Console**):

       publish_site("Added a new post")

### Option 2: write it in RStudio

1. Inside `posts`, make a new folder named like `2027-02-short-title`
2. Copy `_new-post-template.qmd` into it and rename the copy `index.qmd`
3. Open it and click **Visual** at the top left of the editor. That gives you a Word-like editor with bold, headings and a toolbar.
4. Preview with `quarto preview`, then run `source("_blog-tools.R")` and `publish_site("Added a new post")`

The sample welcome post is set to `draft: true`. Edit it, change that line to `draft: false`, and publish.
Any post set to `draft: true` shows in the preview but stays off the live site.

## Using your own address (optional)

You can buy a domain like `jaylensantos.com` from any registrar, which typically costs $10 to $20 a year. Then follow GitHub's guide to custom domains for GitHub Pages. Hosting stays free.
