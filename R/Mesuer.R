rets <- read.csv("Data/returns_daily.csv")
rets$Date <- as.Date(rets$Date)     
str(rets)


est <- tail(rets[rets$Date <= as.Date("2018-12-31"), ],500)

# Estimer Volatiltie pour Block MASI
volatilite_MASI = sd(est$MASI)*sqrt(250)

# Calcul ES et Var

#MASI
alpha_var = 99.5/100
alpha_es = 99/100
moyenne_MASI = 6/100
V1 = 300


mu    <- moyenne_MASI
sigma <- volatilite_MASI
beta  <- 1 - alpha_es                                 

EX_MASI   <- exp(mu + sigma^2 / 2)                                            # E[X]
ES_X_beta <- exp(mu + sigma^2 / 2) * pnorm(sigma - qnorm(beta)) / (1 - beta)  # ES_{1-alpha}(X

ES_MASI <- V1 * (1 - (EX_MASI - alpha_es * ES_X_beta) / (1 - alpha_es))
VaR_MASI = V1 * (1 - qlnorm(1 - alpha_var, mu, sigma))


                                                        
# Obligations
V3        <- 700
Duration  <- 10
sigma_L3  <- V3 * Duration * 0.01                          # 70 MDH

VaR_oblig <- sigma_L3 * qnorm(alpha_var)                   # about 180.31
ES_oblig  <- sigma_L3 * dnorm(qnorm(alpha_es)) / (1 - alpha_es)   # about 186.56


# CAC 40 en MAD
moyenne_CAC = 6/100
moyenne_FX  = 0
V2 = 200

volatilite_CAC = sd(est$CAC)    * sqrt(250)
volatilite_FX  = sd(est$EURMAD) * sqrt(250)
rho_CF         = cor(est$CAC, est$EURMAD)

# Verifier supposition normalite
qqnorm((est$EURMAD-moyenne_FX)/volatilite_FX,main = "QQ-plot normal", pch = 16, cex = 0.6)
qqline((est$EURMAD-moyenne_FX)/volatilite_FX, col = "royalblue", lwd = 1.5)
# et significativite de la correlation
cor.test(est$CAC, est$EURMAD)$p.value

mu2    <- moyenne_CAC + moyenne_FX
sigma2 <- sqrt(volatilite_CAC^2 + volatilite_FX^2 + 2 * rho_CF * volatilite_CAC * volatilite_FX)
beta   <- 1 - alpha_es

VaR_EUR <- V2 * (1 - qlnorm(1 - alpha_var, mu2, sigma2))

EX_EUR       <- exp(mu2 + sigma2^2 / 2)                                              # E[X]
ES_X_beta_EUR <- exp(mu2 + sigma2^2 / 2) * pnorm(sigma2 - qnorm(beta)) / (1 - beta)  # ES_{1-alpha}(X)

ES_EUR <- V2 * (1 - (EX_EUR - alpha_es * ES_X_beta_EUR) / (1 - alpha_es))

Rapport_ES_VaR = cbind("MASI" = ES_MASI/VaR_MASI,"Obligations"=ES_oblig/VaR_oblig,"Europe"=ES_EUR/VaR_EUR)

Rapport_ES_VaR

