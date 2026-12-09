
# dataset = dat
# listvars = ques_mixed
# notNumeric = vec_notNumeric
questionnairetype <- function(dataset,
                              listvars = ques_mixed,
                              notNumeric = vec_notNumeric,
                              verbose=FALSE){

  datasetques <- data.frame(ID = unique(dataset$ID))

  for(c in 1:length(listvars)){
    if(verbose){
      print(c)
    }

    if(any(colnames(dataset) == listvars[c])){
      if(verbose){
        print(listvars[c])
      }

      ## tmp IDs
      tmpid <- dataset$ID[!is.na(dataset[, listvars[c]])]
      ## tmp value variable
      tmpvalue <- dataset[, listvars[c]][!is.na(dataset[, listvars[c]])]
      datasetques[listvars[c]]  <- NA

      if(listvars[c] %in% notNumeric){
        datasetques[datasetques$ID %in% tmpid, listvars[c]] <- tmpvalue
      }else if(is.list(tmpvalue)){
        tmpvalue_tmp <- unique(tmpvalue)
        tmpvalue <- c()
        counter = 1
        for(i in 1:length(tmpvalue_tmp)){
          if(!is.null(tmpvalue_tmp[[i]])){
            tmpvalue[counter] <- paste0(tmpvalue_tmp[[i]], collapse = " - ")
            counter = counter + 1
          }
        }
        datasetques[datasetques$ID %in% tmpid, listvars[c]] <- tmpvalue
      }else{
        datasetques[datasetques$ID %in% tmpid, listvars[c]] <- as.numeric(tmpvalue)
      }
    }
  }
  return(datasetques)
}




















getDescriptives <- function(dataset = questionnaire, regEx,
                            sorted = TRUE,
                            nameAPAtable = NULL){
  x <- dataset[, str_detect(string = colnames(dataset),
                            pattern = regEx)]


  ## table
  tmp_descriptives <- sapply(x, function(x) c(
    "Mean"= mean(x,na.rm=TRUE),
    "SD" = sd(x),
    "Median" = median(x),
    "CoeffofVariation" = sd(x)/mean(x,na.rm=TRUE),
    "Minimum" = min(x),
    "Maximun" = max(x),
    "Lower Quantile" = as.numeric(quantile(x,0)),
    "Upper Quantile" = as.numeric(quantile(x,1)),
    "Skewness" = moments::skewness(x = x),
    "Kurtosis(-3)" = moments::kurtosis(x = x) -3,
    "KS-Test" = ks.test(x = x, y = "pnorm", mean(x), sd(x))$p.value
  )
  )
  tmp_descriptives <- round(x = tmp_descriptives, digits = 2)

  # print(t(tmp_descriptives))


  ## ggplot
  tmp_long <- x %>%
    gather(key="variables", value="value") %>%
    mutate(variables = gsub("\\.", " ",variables)) %>%
    mutate(value = round(as.numeric(value),0))

  if(sorted){
    p <- tmp_long %>%
      mutate(variables = fct_reorder(variables, value)) %>%
      ggplot( aes(x=value, color=variables, fill=variables)) +
      geom_histogram(alpha=0.8, bins = 30) +
      theme(
        legend.position="none",
        panel.spacing = unit(0.1, "lines"),
        strip.text.x = element_text(size = 8)
      ) +
      xlab("") +
      ylab("Frequency") +
      facet_wrap(~variables)
  }else{
    p <- tmp_long %>%
      ggplot( aes(x=value, color=variables, fill=variables)) +
      geom_histogram(alpha=0.8, bins = 30) +
      theme(
        legend.position="none",
        panel.spacing = unit(0.1, "lines"),
        strip.text.x = element_text(size = 8)
      ) +
      xlab("") +
      ylab("Frequency") +
      facet_wrap(~variables)
  }

  print(p)


  ## round digits
  out_tmp <- round(x = t(tmp_descriptives), digits = 2)

  ## stargazer
  if(!is.null(nameAPAtable)){
    notNeeded <- capture.output(stargazer(out_tmp, type = "html", summary = FALSE,
                                          out = paste0(nameAPAtable, ".html")))
  }




  return(out_tmp)
}







## args
# i = 1
# label = searchLogic$label[i]
# regEx = searchLogic$regEx[i]
# dataset = questionnaire
uniDimensionalityTest <- function(label, regEx, dataset){
  tmp_dat <- dataset[, str_detect(string = colnames(dataset),
                                  pattern = regEx)]


  if(label == "Overall"){
    fa_parallel_out <- fa.parallel(x = tmp_dat, fm = "minres", fa="both", main = label, cor = "cor")

  }else if(label == "Trust"){
    fa_parallel_out <- fa.parallel(x = tmp_dat, fm = "minres", fa="both", main = label, cor = "cor")
  }else{
    fa_parallel_out <- fa.parallel(x = tmp_dat, fm = "minres", fa="both", main = label, cor = "poly")

  }

  cat(label, "\n")
  cat("Number of components: ", fa_parallel_out$ncomp, "\n")
  cat("\n")


  return(fa_parallel_out)
}


## args
# i = 2
# label = searchLogic$label[i]
# regEx = searchLogic$regEx[i]
# dataset = questionnaire
# nfac = 1
explorativeFactorAnalysis <- function(label, regEx, dataset, nfac = 1, showCronbach = FALSE){
  tmp_dat <- dataset[, str_detect(string = colnames(dataset),
                                  pattern = regEx)]

  tmp_dat <- tmp_dat[, str_detect(string = colnames(tmp_dat),
                                  pattern = "^mean_", negate = TRUE)]
  ## EFA
  if(label == "Overall"){
    tmp_cor <- cor(tmp_dat)

    tmp_fa_out <- fa(r = tmp_dat, nfactors = nfac, rotate = "promax", cor ="cor")
  }else if(label == "Trust"){
    tmp_cor <- cor(tmp_dat)

    tmp_fa_out <- fa(r = tmp_dat, nfactors = nfac, rotate = "promax", cor ="cor")
  }else{
    tmp_cor <- polychoric(tmp_dat)
    tmp_cor <- tmp_cor$rho

    tmp_fa_out <- fa(r = tmp_dat, nfactors = nfac, rotate = "promax", cor ="poly")
  }


  ## get various goodness of fit statistics
  tmp_fa_out_fs <- factor.stats(r = tmp_dat,
                                f = tmp_fa_out)


  ## get factor scores
  if(nfac == 1){
    tmp_fs <- factor.scores(tmp_dat, tmp_fa_out, method="Thurstone")
  }else{
    tmp_fs <- factor.scores(tmp_dat, tmp_fa_out, method="tenBerge")
  }


  # print(label)
  ## print some standard tests
  # Cronbachs Alpha
  if(showCronbach){
    rel_cronbach <- psych::alpha(tmp_cor)
    cat("Cronbachs Alpha:", round(x = rel_cronbach$total$raw_alpha, digits = 2), "\n")
  }


  # Kaiser, Meyer, Olkin Measure
  tmpKMO <- psych::KMO(tmp_cor)
  if(any(tmpKMO$MSAi < .6)){
    cat("KMO criteria is to low (< .6) for:", "\n",
        names(tmpKMO$MSAi[tmpKMO$MSAi < .6]), "\n",
        "mean KMO:", round(x = tmpKMO$MSA, digits = 2), "\n")
  }



  return(list(tmp_fa_out, tmp_fa_out_fs, tmp_fs))
}


##################################################################

getLCAfitstatistics <- function(listMplusOutput){
  ### extract model params
  mat <- matrix(data = NA, nrow = length(listMplusOutput), ncol = 9)

  for(i in 1:length(listMplusOutput)){
    # print(i)

    res <- listMplusOutput[[i]]

    tmp_CAIC <- -2*res$results$summaries$LL +
      res$results$summaries$Parameters * (log(res$results$summaries$Observations)+1)


    mat[i,] <- c(i+1,

                 res$results$summaries$LL,

                 res$results$summaries$AIC,
                 res$results$summaries$BIC,
                 res$results$summaries$aBIC,
                 tmp_CAIC,


                 res$results$summaries$BLRT_PValue,
                 res$results$summaries$T11_VLMR_PValue,

                 res$results$summaries$Entropy)
  }


  mat <- as.data.frame(mat)
  colnames(mat) <- c("Classes", "LL", "AIC", "BIC", "SABIC", "CAIC", "BLRTp", "VLMRLRTp", "Entropy")

  ## plot model results
  mat_tmp <- mat
  mat_tmp$LL <- NULL
  mat_tmp <- mat_tmp[,1:5]

  mat_long <- gather(mat_tmp, fitstatistic, value, AIC:CAIC, factor_key=TRUE)
  p <- ggplot(mat_long, aes(x = Classes, y = value, colour = fitstatistic, group = fitstatistic)) +
    geom_line()
  print(p)



  return(mat)
}




######################################
model_lavaan <- function(vars = NULL, labelLatentVar, verbose=FALSE){
  vec_mod <- c()
  for(i in 1:length(vars)){
    vec_mod[i] <- paste0(c(vars[i], " + "), collapse = "")
  }
  vec_mod[length(vec_mod)] <- gsub(pattern = "+", fixed = TRUE, replacement = "", x = vec_mod[length(vec_mod)])
  vec_mod <- paste(vec_mod,collapse="")
  mod <- paste0(labelLatentVar, " =~ ",vec_mod)
  mod <- str_trim(string = mod)

  if(verbose){
    print(mod)
  }

  return(mod)
}



###
getCorrelatedResidualsSyntax <- function(vec_variables, labelLatentLabel, verbose=FALSE){
  tmp_CFA <- model_lavaan(vars = vec_variables, labelLatentVar = labelLatentLabel)

  mat <- matrix(data = NA, nrow = length(vec_variables), ncol = length(vec_variables))
  mat <- lower.tri(x = mat, diag = FALSE)

  h = 1
  vec_CR <- c()
  for(c in 1:length(vec_variables)){
    for(r in 1:length(vec_variables)){
      if(mat[r,c]){
        # cat(paste0(vec_variables[c], " ~~ v",h, "*", vec_variables[r]), "\n")
        vec_CR[h] <- paste0(vec_variables[c], " ~~ v",h, "*", vec_variables[r])
        h=h+1
      }
    }

  }

  out <- paste0(tmp_CFA, "\n\n#correlated residuls:\n", paste0(vec_CR, collapse = "\n"))
  if(verbose){
    cat(out)
  }
  return(out)
}



###
getCrossValidationSyntax <- function(fittedModel, verbose=FALSE){
  E.coefs <- parameterEstimates(fittedModel)
  E.coefs
  C.syntax <- ""
  check_latent = 1
  for (i in 1:nrow(E.coefs)) {
    if (E.coefs$op[i] == "~1") {
      C.syntax <- c(C.syntax, paste0(E.coefs$lhs[i], " ~ ", E.coefs$est[i], "*1"))
    }else if(E.coefs$op[i] == "=~"){

      if(check_latent == 1){
        C.syntax <- c(C.syntax, paste0(E.coefs$lhs[i], E.coefs$op[i],
                                       E.coefs$est[i], "*", E.coefs$rhs[i]))
        check_latent = check_latent + 1
      }else{
        C.syntax <- c(C.syntax, paste0("+",
                                       E.coefs$est[i], "*", E.coefs$rhs[i]))
      }
    }else{
      C.syntax <- c(C.syntax, paste0(E.coefs$lhs[i], E.coefs$op[i],
                                     E.coefs$est[i], "*", E.coefs$rhs[i]))
      check_latent = 1
    }
  }



  C.syntax <- paste(C.syntax[1:length(C.syntax)-1], collapse = "\n")
  # C.syntax <- paste(C.syntax, collapse = "\n")
if(verbose){
  cat(C.syntax)
}
  return(C.syntax)
}



##########################################
##########################################
# dataset = questionnaire_reduced
# nRep = 5
# lavaanSyntax = mod_lavaan
crossValidationCFA <- function(dataset = questionnaire_reduced, nRep = 100, lavaanSyntax = mod_lavaan){
  for(i in 1:nRep){
    ## generate train and test data sets
    dt = sort(sample(nrow(questionnaire_reduced), nrow(questionnaire_reduced)*.60))
    train<-questionnaire_reduced[dt,]
    test<-questionnaire_reduced[-dt,]

    ## fit train data set
    ## MLR estimator
    fit_train <-cfa(mod_lavaan, data = train, estimator = "MLR")
    # summary(fit_train, standardized = TRUE, fit.measure=TRUE)

    ## fit test data set
    # > fix parameter estimates
    out_SyntaxCrossValidation <- getCrossValidationSyntax(fittedModel = fit_train)

    fit_test <-cfa(out_SyntaxCrossValidation, data = test, estimator = "MLR")
    # summary(fit_test, standardized = TRUE, fit.measure=TRUE)

    tmp_fit <- round(fitmeasures(fit_test,
                                 fit.measures =c("aic", "bic", "logl", "pvalue",
                                                 "rmsea", "rmsea.ci.lower", "rmsea.ci.upper",
                                                 "srmr", "cfi", "tli")), digits = 3)

    if(i == 1){
      out_fit <- tmp_fit
    }else{
      out_fit <- rbind(out_fit, tmp_fit)
    }
  }
  return(as.data.frame(out_fit))
}














##########################################
##########################################
# dataset = questionnaire_reduced
# regularExp = "^HEXACO-A"
# labelLatent = "risk"
# showPlots = FALSE
# computeEFA = FALSE
# computeCFA = FALSE
# computeCFAMplus = TRUE

CFAstats <- function(dataset, regularExp, labelLatent = "latentVar",
                     showPlots = FALSE,
                     computeEFA=FALSE,
                     computeCFA = FALSE,
                     computeCFAMplus = FALSE){


  out_list <- list()


  tmp_correlation <- cor(dataset[, str_detect(string = colnames(dataset),
                                              pattern = regularExp)]
                         , use = "pairwise.complete.obs")

  ### show descriptive statistics
  if(showPlots){
    ## plot correlation matrix
    psych::cor.plot(r = tmp_correlation,
                    upper = FALSE, xlas = 2, main = labelLatent)

    ## get descriptive statistics
    tmp <- getDescriptives(dataset = dataset, regEx = regularExp, sorted = TRUE)
    cat("descriptive statistics:", "\n")
    print(tmp)

    out_list$desTable <- tmp
  }


  # > remove "-" from variables
  tmp_vars <- str_subset(string = colnames(dataset), pattern = regularExp)

  names(dataset)[names(dataset) %in% tmp_vars] <- str_remove_all(string = tmp_vars, pattern = "-")
   # and regularExp
  regularExp <- str_remove_all(string = regularExp , pattern = "-")

  tmp_vars <- str_subset(string = colnames(dataset), pattern = regularExp)


  cat("\n\nvariables under investigation: ", tmp_vars, "\n\n")

  ### Cronbachs Alpha
  rel_cronbach <- psych::alpha(tmp_correlation)
  cat("Cronbachs Alpha:", round(x = rel_cronbach$total$raw_alpha, digits = 2), "\n")

  out_list$cronbachAlpha <- rel_cronbach


  ### EFA in psych
  if(computeEFA){
    tmp_dim <- uniDimensionalityTest(label = labelLatent,
                                     regEx = regularExp, dataset = dataset)
    tmp_EFA <- explorativeFactorAnalysis(label = labelLatent,
                                         regEx = regularExp,
                                         dataset = dataset, nfac = 1)
    cat("EFA factor loadings (1 factor solution):", "\n")
    print(tmp_EFA[[1]]$loadings)

    out_list$dimTest <- tmp_dim
    out_list$EFA <- tmp_EFA
  }



  ### CFA in lavaan
  if(computeCFA){
    mod_lavaan <- model_lavaan(vars = tmp_vars, labelLatentVar = labelLatent)
    ### MLM estimator
    fit <-cfa(mod_lavaan, data = dataset, estimator = "MLR")
    ### WLSMV estimator
    # fit <-cfa(mod_lavaan, data = dataset, estimator = "WLSMV")
    # summary
    cat("CFA summary and fit statistics:", "\n")
    print(summary(fit, standardized = TRUE, fit.measures = TRUE))
    # semplot
    semPlot::semPaths(object = fit, what = "std", edge.label.cex = 0.5)
    cat("CFA first 6 Modification Indices:", "\n")
    print(head(modificationindices(fit, sort=T)))

    out_list$CFA <- fit
  }


  ### CFA in Mplus
  if(computeCFAMplus){
    tmp_dat_Mplus <- dataset[,tmp_vars]

    # if any var name >= 8
    if(any(nchar(colnames(tmp_dat_Mplus)) >= 8)){
      tmp_names <- str_extract(string = colnames(tmp_dat_Mplus), pattern = "[:alpha:]*")
      # and all var name equal
      if(sum(duplicated(x = tmp_names)) == ncol(tmp_dat_Mplus) - 1){
        tmp_names <- str_sub(string = tmp_names, start = 1, end = 5)
        tmp_names <- paste0(tmp_names, 1:length(tmp_names))

        colnames(tmp_dat_Mplus) <- tmp_names
      }
    }


    ### generate Syntax:
    ## var names
    tmp_vars <- paste0(paste0(colnames(tmp_dat_Mplus), collapse = "\n"), ";")

    ## CFA
    vec_variables <- colnames(tmp_dat_Mplus)
    vec_CFA <- c()
    for(i in 1:ncol(tmp_dat_Mplus)){
      if(i == 1){
        vec_CFA[i] <- paste0(labelLatent, " BY ", vec_variables[i], "*(p", i, ")")
      }else{
        vec_CFA[i] <- paste0(vec_variables[i], "(p", i, ")")

      }
    }

    tmp_CFA <- paste0(paste0(vec_CFA, collapse = "\n"), ";")

    ## errors
    tmp_errors <- paste0(paste0(colnames(tmp_dat_Mplus), "(e", 1:ncol(tmp_dat_Mplus), ")",
                                collapse = "\n"), ";")

    tmp_p <- paste0("p", 1:ncol(tmp_dat_Mplus), collapse = " + \n")
    tmp_e <- paste0("e", 1:ncol(tmp_dat_Mplus), collapse = " + \n")


    ### run CFA
    tmp_CFA_Mplus  <- mplusObject(

      TITLE = paste0("CFA for scale ", labelLatent),

      DATA = "LISTWISE=ON;",

      VARIABLE = paste0("usevariables =", tmp_vars),

      ANALYSIS =
        "
    type=general;
    estimator = MLR;
  ",
  MODEL =paste0(tmp_CFA, "\n\n",
                labelLatent, "@1", "\n\n",
                tmp_errors),

  MODELCONSTRAINT  =paste0("NEW(CM_True); ! True-Score variance", "\n",
                           "CM_True = ((", tmp_p, ")**2)*1.0;", "\n\n",

                           "NEW(CM_Error); ! error variance", "\n",
                           "CM_Error = (", tmp_e,");", "\n\n",

                           "NEW(CM_OMEGA); ! compute OMEGA (true-Score variance / total variance)", "\n",
                           "CM_OMEGA = (CM_True)/(CM_True + CM_Error);"),
  PLOT =
    "
    type = plot3;
  ",

  OUTPUT = "sampstat standardized stdyx residual modindices;",
  usevariables = colnames(tmp_dat_Mplus),
  rdata = tmp_dat_Mplus)




    res <- mplusModeler(tmp_CFA_Mplus,
                        modelout = paste0("CFA_", labelLatent, ".inp"),
                        run = 1L)

    cat("\n\nCFA Mplus summary and fit statistics:", "\n")
    print(res)

    ### get Mc Donalds Omega
    tmp_omega <- res$results$parameters$unstandardized[res$results$parameters$unstandardized$param == "CM_OMEGA",]
    L = log(tmp_omega$est/(1-tmp_omega$est))
    SEL = tmp_omega$se/(tmp_omega$est*(1-tmp_omega$est))
    CI_L_LO = L - 1.96*SEL
    CI_L_UP = L + 1.96*SEL
    CI_R_LO = 1/(1+exp(-CI_L_LO))
    CI_R_UP = 1/(1+exp(-CI_L_UP))

    cat("\nMC Donalds Omega: ", round(x = tmp_omega$est, digits = 2), "[",
        round(x = CI_R_LO, digits = 2), ",",
        round(x = CI_R_UP, digits = 2), "]"
    )


    out_list$CFAmplus <- res


  }

  return(out_list)
}



