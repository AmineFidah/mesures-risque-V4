# ---- Variances, correlation and Euler ratio (Corollary 8.43) ----
sigma_C <- sd(est$CAC)    * sqrt(250)          # annual equity volatility
sigma_F <- sd(est$EURMAD) * sqrt(250)          # annual FX volatility
rho     <- cor(est$CAC, est$EURMAD)            # CAC / EUR-MAD correlation

cov_C <- sigma_C^2 + rho * sigma_C * sigma_F   # Cov(r_C, r_C + r_F)
cov_F <- sigma_F^2 + rho * sigma_C * sigma_F   # Cov(r_F, r_C + r_F)

recap <- data.frame(
  Grandeur = c("Variance actions sigma_C^2", "Variance change sigma_F^2", "Correlation rho",
               "Cov(r_C, r_2)", "Cov(r_F, r_2)", "Ratio actions / change"),
  Valeur   = c(sigma_C^2, sigma_F^2, rho, cov_C, cov_F, cov_C / cov_F)
)
print(recap, digits = 4, row.names = FALSE)


# Hedging potential(?)
sigma_2     <- sqrt(sigma_C^2 + sigma_F^2 + 2 * rho * sigma_C * sigma_F)
sigma_indep <- sqrt(sigma_C^2 + sigma_F^2)
seuil       <- -sigma_F / (2 * sigma_C)
c(sigma_2 = sigma_2, sigma_indep = sigma_indep, sigma_couvert = sigma_C, rho = rho, seuil = seuil)

q5 <- quantile(est$CAC, 0.05)
c(moyenne_change_pires_jours_bp = 10**4 * mean(est$EURMAD[est$CAC <= q5]))
cor.test(est$CAC, est$EURMAD)$p.value


