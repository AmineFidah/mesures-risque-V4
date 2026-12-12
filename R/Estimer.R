library(MASS)

rets <- read.csv("Data/returns_daily.csv")
rets$Date <- as.Date(rets$Date)     
str(rets)


est <- tail(rets[rets$Date <= as.Date("2018-12-31"), ],500)


# ---- Perte journalière du bloc de marché (MDH) ----
L <- 300 * (1 - exp(est$MASI)) + 200 * (1 - exp(est$CAC_MAD))
n <- length(L)

alpha_var <- 0.99
alpha_es  <- 0.975

# =========================================================
# 1. Méthode empirique
# =========================================================
L_trie <- sort(L)

VaR_emp <- L_trie[ceiling(n * alpha_var)]                 

k      <- ceiling(n * alpha_es)                          
ES_emp <- (sum(L_trie[(k + 1):n]) + (k - n * alpha_es) * L_trie[k]) / (n * (1 - alpha_es))

# =========================================================
# 2. Normale ajustée (EMV)
# =========================================================
mu_hat    <- mean(L)
sigma_hat <- sqrt(mean((L - mu_hat)^2))                 

VaR_norm <- mu_hat + sigma_hat * qnorm(alpha_var)
ES_norm  <- mu_hat + sigma_hat * dnorm(qnorm(alpha_es)) / (1 - alpha_es)

##### Comparaison fit a loi normale
# Estimation de nu par EMV (sur L*100 pour aider la convergence)
fit_t <- fitdistr(L * 100, "t", start = list(m = 0, s = 250, df = 5),
                  lower = c(-100, 1, 2.1))
nu <- fit_t$estimate["df"]                          # environ 5,7

par(mfrow = c(1, 2))

# QQ-plot normal
qqnorm(L, main = "QQ-plot normal", pch = 16, cex = 0.6)
qqline(L, col = "royalblue", lwd = 1.5)

# QQ-plot Student
qqplot(qt(ppoints(length(L)), df = nu), L,
       main = sprintf("QQ-plot Student (nu = %.1f)", nu),
       xlab = "Quantiles théoriques t", ylab = "Quantiles empiriques (MDH)",
       pch = 16, cex = 0.6)
qqline(L, distribution = function(p) qt(p, df= nu), col = "royalblue", lwd = 1.5)

par(mfrow = c(1, 1))

c(asym = mean((L - mean(L))^3) / sd(L)^3,
  exc_kurt = mean((L - mean(L))^4) / sd(L)^4 - 3)
# =========================================================
# 3. Valeurs extrêmes (POT / GPD)
# =========================================================
# Log-vraisemblance négative de la GPD (paramètres : xi, log(beta))
logvraisn_gpd <- function(p, y) {
  xi <- p[1]; beta <- exp(p[2])
  if (abs(xi) < 1e-8) return(length(y) * log(beta) + sum(y) / beta)   # cas exponentiel
  z <- 1 + xi * y / beta
  if (any(z <= 0)) return(1e10)                                       # hors du support
  length(y) * log(beta) + (1 + 1 / xi) * sum(log(z))
}

q_seuil <- 0.90
u   <- L_trie[floor(n * q_seuil)]          # seuil : quantile 90 %
y   <- L[L > u] - u                        # excès au-dessus du seuil
N_u <- length(y)

fit  <- optim(c(0.1, log(mean(y))), logvraisn_gpd, y = y,
              control = list(reltol = 1e-12, maxit = 5000))
xi   <- fit$par[1]
beta <- exp(fit$par[2])

VaR_pot <- function(a) u + beta / xi * ((n / N_u * (1 - a))^(-xi) - 1)

VaR_POT <- VaR_pot(alpha_var)
ES_POT  <- VaR_pot(alpha_es) / (1 - xi) + (beta - xi * u) / (1 - xi)   # valable si xi < 1

# =========================================================
# Tableau récapitulatif
# =========================================================
resultats <- data.frame(
  Methode = c("Empirique", "Normale ajustée", "POT (u = q90 %)"),
  VaR_99  = c(VaR_emp, VaR_norm, VaR_POT),
  ES_975  = c(ES_emp,  ES_norm,  ES_POT)
)
resultats$ratio <- resultats$ES_975 / resultats$VaR_99
print(resultats, digits = 3)
cat(sprintf("POT : u = %.2f, N_u = %d, xi = %.3f, beta = %.3f\n", u, N_u, xi, beta))





