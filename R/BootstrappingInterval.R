# Estimateurs empiriques (mêmes conventions que la méthode 1)
var_emp <- function(x, a) sort(x)[ceiling(length(x) * a)]
es_emp  <- function(x, a) {
  s <- sort(x); n <- length(s); k <- ceiling(n * a)
  (sum(s[(k + 1):n]) + (k - n * a) * s[k]) / (n * (1 - a))
}

n <- length(L)          # 500 : taille de CHAQUE rééchantillon
B <- 10000              # nombre de rééchantillons
set.seed(777)

boot <- matrix(NA, nrow = B, ncol = 2, dimnames = list(NULL, c("VaR99", "ES975")))
for (b in 1:B) {
  x <- sample(L, size = n, replace = TRUE)     # 1. rééchantillon avec remise
  boot[b, "VaR99"] <- var_emp(x, 0.99)         # 2. recalcul
  boot[b, "ES975"] <- es_emp(x, 0.975)
}

# 3. Intervalle : quantiles 2,5 % et 97,5 % des B valeurs
IC <- apply(boot, 2, quantile, probs = c(0.025, 0.975))
se <- apply(boot, 2, sd)

data.frame(estimation = c(var_emp(L, 0.99), es_emp(L, 0.975)),
           borne_inf  = IC[1, ], borne_sup = IC[2, ], ecart_type = se)

# Visualisation de la distribution bootstrap
par(mfrow = c(1, 2))
hist(boot[, "VaR99"], breaks = 50, main = "Bootstrap VaR 99 %", xlab = "MDH")
abline(v = IC[, "VaR99"], col = "red", lty = 2)
hist(boot[, "ES975"], breaks = 50, main = "Bootstrap ES 97,5 %", xlab = "MDH")
abline(v = IC[, "ES975"], col = "red", lty = 2)
par(mfrow = c(1, 1))