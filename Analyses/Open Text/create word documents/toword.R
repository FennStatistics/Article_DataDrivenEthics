# ==============================================================================
# R-Code - get word documents for QCAmap
# date of creation: August 2023
# authors: Julius
# ==============================================================================

# sets the directory of location of this script as the current directory
setwd(dirname(rstudioapi::getSourceEditorContext()$path))
# clean environment and plots
# rm(list=ls(all=TRUE))
# graphics.off()

createWordDocs <- FALSE

############################################################################
# Load packages, functions, data
############################################################################

################
# packages
################
# if packages are not already installed, the function will install and activate them
usePackage <- function(p) {
  if (!is.element(p, installed.packages()[,1]))
    install.packages(p, dep = TRUE)
  require(p, character.only = TRUE)
}
## Error handling installing packages in base R
# options(repos="https://CRAN.R-project.org")

usePackage("xlsx")
usePackage("officer")
usePackage("tidyverse")

rm(usePackage)

################
# functions
################


################
# data
################
dir()
dat <- xlsx::read.xlsx2(file = "text_out.xlsx", sheetIndex = 1)

if(createWordDocs){
  setwd("docx files")
  for(i in 1:nrow(dat)){
    word_doc <- read_docx()
    word_doc <- word_doc %>%
      body_add_par(dat$text_morallyRight[i])
    print(word_doc, paste0(dat$X.[i], ".docx"))
  }
  setwd("..")
}



############################################################################
# random -> first coding process
############################################################################
dat_subset <- dat[sample(x = 1:579, size = 29, replace = FALSE),]
summary(nchar(x = dat_subset$text_morallyRight))

if(createWordDocs){
  setwd("docx files subset")
  for(i in 1:nrow(dat_subset)){
    word_doc <- read_docx()
    word_doc <- word_doc %>%
      body_add_par(dat_subset$text_morallyRight[i])
    print(word_doc, paste0(dat_subset$X.[i], ".docx"))
  }
  setwd("..")
}





############################################################################
# systematically -> second coding process
############################################################################

### load data from first coding process
firstCoding <- readRDS(file = "DocumentStatistics.rds")


setwd("docx files")
consideredDocuments <- dir()

## not consider documents of first coding process
length(consideredDocuments)
consideredDocuments <- consideredDocuments[!consideredDocuments %in% unique(firstCoding$Document)]
length(consideredDocuments)

dat_subset <- dat[dat$X. %in% str_remove(string = consideredDocuments, pattern = ".docx"),]


## average for each rater
#> + 11 for all raters
(length(consideredDocuments) - 11) / 7


## find 11 documents which are coded by all raters
mean(nchar(x = dat_subset$text_morallyRight))

#> check of around equal text length
dat_subset_sample <- dat_subset[sample(x = 1:nrow(dat_subset), size = 11, replace = FALSE),]
mean(nchar(x = dat_subset_sample$text_morallyRight))
while(mean(nchar(x = dat_subset_sample$text_morallyRight)) < mean(nchar(x = dat_subset$text_morallyRight)) - 5 |
      mean(nchar(x = dat_subset_sample$text_morallyRight)) > mean(nchar(x = dat_subset$text_morallyRight)) + 5){
  dat_subset_sample <- dat_subset[sample(x = 1:nrow(dat_subset), size = 11, replace = FALSE),]
}

mean(nchar(x = dat_subset_sample$text_morallyRight))
mean(nchar(x = dat_subset$text_morallyRight))



## find 11 documents which are coded by all raters
consideredDocuments_ALL <- paste0(dat_subset_sample$X., ".docx")
length(consideredDocuments)
consideredDocuments <- consideredDocuments[!consideredDocuments %in% consideredDocuments_ALL]
length(consideredDocuments)


consideredDocuments_ALL

## get for every rater her / his unique documents
length(consideredDocuments) / 7


consideredDocuments_Raters <- consideredDocuments
list_documentsXRaters <- list()
vec_nchar_means <- c()
count <- 1
for(j in 1:7){
  tmp_sample <- sample(x = consideredDocuments_Raters, size = 77, replace = FALSE)
  list_documentsXRaters[[j]] <- tmp_sample
  consideredDocuments_Raters <- consideredDocuments_Raters[!consideredDocuments_Raters %in% tmp_sample]

  vec_nchar_means[count] <- mean(nchar(dat_subset[paste0(dat_subset$X., ".docx") %in% tmp_sample,"text_morallyRight"]))
  count = count + 1
}
sd(vec_nchar_means)
vec_nchar_means




## copy all documents to respective folders and use list_documentsXRaters
setwd("..")
setwd("docx files - second coding process")

Raters <- unique(firstCoding$Rater)
Raters <- Raters[Raters != "Philipp"]
Raters <- c(Raters, "Julius")
Raters

tmp_from_static <- "C:/Users/fenn/Nextcloud/Artikel Data Driven Ethics/Analyses/Open Text/create word documents/docx files/"

for(j in 1:7){
  dir.create(path = Raters[j])

  tmp_docs_rater <- c(list_documentsXRaters[[j]], consideredDocuments_ALL)

  for(i in 1:length(tmp_docs_rater)){
    tmp_to <- paste0(getwd(), "/", Raters[j], "/", tmp_docs_rater[i])
    tmp_from <- paste0(tmp_from_static, tmp_docs_rater[i])
    file.copy(from = tmp_from, to = tmp_to, overwrite = FALSE)
  }

}


