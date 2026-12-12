nu <- 4
set.seed(777)
#Daily returns

rets <- read.csv("Data/returns_daily.csv")
rets$Date <- as.Date(rets$Date)     
str(rets)


est <- tail(rets[rets$Date <= as.Date("2018-12-31"), ],500)
# ---- 1. Kendall's tau MASI / Europe on weekly returns ----
wk <- read.csv("Data/returns_weekly.csv")
wk$Date <- as.Date(wk$Date)
wk <- wk[wk$Date >= min(est$Date) & wk$Date <= as.Date("2018-12-31"), ]   
y1 <- wk$MASI
y2 <- wk$CAC_MAD
n  <- length(y1)

somme <- 0
for (i in 1:(n - 1)) {
  for (j in (i + 1):n) {
    somme <- somme + sign((y1[i] - y1[j]) * (y2[i] - y2[j]))
  }
}
tau12 <- somme / choose(n, 2)      
tau12                              

# Matrice Correlation R
tau <- matrix(c(1,     tau12, 0.2,
                tau12, 1,     0.2,
                0.2,   0.2,   1), nrow = 3, byrow = TRUE)


R <- sin(pi * tau / 2)

# Decomposition Cholesky
n <- 10**6

## Verifier Symmetrie,Definite positive

R == t(R) # TRUE
eigen(R) # lambda_i > 0


## Cholesky

A <- t(chol(R))
eps <- matrix(rnorm(3 * n), nrow = n)
Z <- eps  %*% t(A)

#Copule Gaussienne
U <- pnorm(Z)
set.seed(777)

# ---- 1. Kendall's tau MASI / Europe on weekly returns ----
wk <- read.csv("Data/returns_weekly.csv")
wk$Date <- as.Date(wk$Date)
wk <- wk[wk$Date >= min(est$Date) & wk$Date <= as.Date("2018-12-31"), ]   # same window as Étape 1

y1 <- wk$MASI
y2 <- wk$CAC_MAD
n  <- length(y1)

somme <- 0
for (i in 1:(n - 1)) {
  for (j in (i + 1):n) {
    somme <- somme + sign((y1[i] - y1[j]) * (y2[i] - y2[j]))
  }
}
tau12 <- somme / choose(n, 2)      
tau12                              # 0.118476

# Matrice Correlation R
tau <- matrix(c(1,     tau12, 0.2,
                tau12, 1,     0.2,
                0.2,   0.2,   1), nrow = 3, byrow = TRUE)


R <- sin(pi * tau / 2)

# Decomposition Cholesky
n <- 10**6

## Verifier Symmetrie,Definite positive

R == t(R) # TRUE
eigen(R) # lambda_i > 0


## Cholesky

A <- t(chol(R))
eps <- matrix(rnorm(3 * n), nrow = n)
Z <- eps  %*% t(A)
cor(Z)-R

#Copule Gaussienne
U_Gauss <- pnorm(Z)

#Copule Student
W <- rchisq(n,df = nu)
U_stud <- pt(Z/sqrt(W/nu),df = nu)

#Agrregatio des pertes

V1 <- 300
moyenne_MASI <- 0.06
volatilite_MASI <- sd(est$MASI) * sqrt(250)

V2 = 200
moyenne_CAC = 6/100
moyenne_FX  = 0


volatilite_CAC = sd(est$CAC)    * sqrt(250)
volatilite_FX  = sd(est$EURMAD) * sqrt(250)
rho_CF         = cor(est$CAC, est$EURMAD)

mu2    <- moyenne_CAC + moyenne_FX
sigma2 <- sqrt(volatilite_CAC^2 + volatilite_FX^2 + 2 * rho_CF * volatilite_CAC * volatilite_FX)
pertes <- function(U) {
  L1 <- V1 * (1 - exp(moyenne_MASI + volatilite_MASI * qnorm(1 - U[, 1])))   # MASI
  L2 <- V2 * (1 - exp(mu2          + sigma2          * qnorm(1 - U[, 2])))   # Europe
  L3 <- 700 * 10 * 0.01 * qnorm(U[, 3])                                      # bonds: 70 * Phi^-1(U)
  cbind(L1 = L1, L2 = L2, L3 = L3, S = L1 + L2 + L3)
}

ES_emp <- function(x, a = 0.99) mean(x[x >= quantile(x, a)])   # average of the worst 1%

resultat <- function(U) {
  L    <- pertes(U)
  ES_i <- apply(L[, c("L1", "L2", "L3")], 2, ES_emp)        # standalone ES
  ES_S <- ES_emp(L[, "S"])                                   # ES of the total
  c(ES_i, somme_ES = sum(ES_i), ES_total = ES_S)
}

tab <- rbind(Gauss = resultat(U_Gauss), Student = resultat(U_stud))
round(tab, 2)

# Coefficient depedence en queue
lambda_t <- function(rho, nu) 2 * pt(-sqrt((nu + 1) * (1 - rho) / (1 + rho)), df = nu + 1)

Lambda <- lambda_t(R, nu)        
diag(Lambda) <- 1                
dimnames(Lambda) <- list(c("MASI", "EUR", "OBL"), c("MASI", "EUR", "OBL"))
round(Lambda, 3)                 


#Diversification Benefit
DB_MDH <- tab[, "somme_ES"] - tab[, "ES_total"]
DB_pct <- 100 * (1 - tab[, "ES_total"] / tab[, "somme_ES"])

DB_MDH
DB_pct

#Allocagtion Euler vs Allocation Poroprtionelle
L    <- pertes(U_stud)
pire <- L[, "S"] >= quantile(L[, "S"], 0.99)

AC_euler <- colMeans(L[pire, c("L1", "L2", "L3")])
ES_i     <- apply(L[, c("L1", "L2", "L3")], 2, ES_emp)
AC_prop  <- ES_emp(L[, "S"]) * ES_i / sum(ES_i)

round(rbind(Euler = AC_euler, Proportionnelle = AC_prop), 2)
