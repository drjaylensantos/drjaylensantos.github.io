# Blog tools for Jaylen's website ------------------------------------------
#
# HOW TO USE
# 1. Open this website project in RStudio.
# 2. Run this line once per session (or click "Source" at the top of this file):
#        source("_blog-tools.R")
# 3. Then use the two functions below.
#
#    Turn a Word document into a blog post:
#        post_from_word("~/Documents/my-post.docx",
#                       title = "What a strengths-based paper looks like",
#                       description = "One sentence for the blog page.",
#                       categories = "Research")
#
#    Put the site online (and back up your files on GitHub):
#        publish_site("Added a new post")
#
# Categories you can use: "Research", "Academia", "Life" (or several, like c("Research", "Academia"))
# ---------------------------------------------------------------------------

# Makes a short, web-safe folder name from a title, like "what-a-strengths-based-paper"
.slugify <- function(x, max_words = 6) {
  x <- tolower(x)
  x <- gsub("[^a-z0-9 ]+", "", x)
  words <- strsplit(trimws(x), "\\s+")[[1]]
  paste(head(words, max_words), collapse = "-")
}

post_from_word <- function(docx,
                           title = NULL,
                           description = "",
                           categories = "Research",
                           date = Sys.Date(),
                           draft = FALSE,
                           open = TRUE) {
  docx <- normalizePath(path.expand(docx), mustWork = TRUE)
  if (is.null(title)) title <- tools::file_path_sans_ext(basename(docx))

  folder <- file.path("posts", paste0(format(as.Date(date)), "-", .slugify(title)))
  if (dir.exists(folder)) stop("A post folder already exists: ", folder,
                               "\nPick a different title or date, or delete that folder first.")
  dir.create(folder, recursive = TRUE)

  # Convert Word to Markdown with Quarto's built-in Pandoc.
  # Pictures in the Word file are saved into the post's "media" folder.
  body_file <- tempfile(fileext = ".md")
  old_wd <- setwd(folder)
  on.exit(setwd(old_wd), add = TRUE)
  status <- system2("quarto",
                    c("pandoc", shQuote(docx),
                      "--from", "docx", "--to", "markdown-simple_tables-multiline_tables-grid_tables",
                      "--wrap=none", "--extract-media=.", "--shift-heading-level-by=1",
                      "-o", shQuote(body_file)))
  setwd(old_wd)
  if (status != 0) stop("Couldn't convert the Word file. Is Quarto installed and is the file a .docx?")

  body <- readLines(body_file, warn = FALSE, encoding = "UTF-8")
  # Word's "Title" line usually comes through as the first heading; drop it if it repeats the title
  first <- which(nzchar(trimws(body)))[1]
  if (!is.na(first) && grepl("^#+\\s", body[first]) &&
      tolower(trimws(sub("^#+\\s*", "", body[first]))) == tolower(trimws(title))) {
    body <- body[-first]
  }

  esc <- function(x) gsub('"', '\\\\"', x)
  cats <- paste0("[", paste(categories, collapse = ", "), "]")
  header <- c("---",
              paste0('title: "', esc(title), '"'),
              paste0('description: "', esc(description), '"'),
              paste0('date: "', format(as.Date(date)), '"'),
              paste0("categories: ", cats),
              paste0("draft: ", tolower(as.character(draft))),
              "---", "")
  post_file <- file.path(folder, "index.qmd")
  writeLines(c(header, body), post_file, useBytes = TRUE)

  message("Made your post: ", post_file)
  message("Check it with quarto preview, then run publish_site(\"Added a new post\").")
  if (open && requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
    rstudioapi::navigateToFile(post_file)
  }
  invisible(post_file)
}

publish_site <- function(message = "Updated the website") {
  # 1. Build and upload the website
  status <- system2("quarto", c("publish", "gh-pages", "--no-prompt", "--no-browser"))
  if (status != 0) stop("Publishing didn't finish. Scroll up for the error and send it to Claude.")

  # 2. Back up your editable files to GitHub (the "master" branch)
  if (requireNamespace("gert", quietly = TRUE)) {
    changed <- gert::git_status()
    if (nrow(changed) > 0) {
      gert::git_add(".")
      gert::git_commit(message)
    }
    gert::git_push()
    message("Backed up your files on GitHub.")
  } else {
    message("Skipped the backup: install the 'gert' package to turn it on.")
  }
  message("Done! Your site updates at https://drjaylensantos.github.io in a minute or two.")
}
