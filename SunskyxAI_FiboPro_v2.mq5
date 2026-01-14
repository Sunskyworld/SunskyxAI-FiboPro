//+------------------------------------------------------------------+
//|                                   SunskyxAI_FiboPro_v2.mq5       |
//|                   Advanced Intelligent Multi-Asset Trading Bot   |
//|                        Institutional-Grade Expert Advisor        |
//+------------------------------------------------------------------+
#property copyright "Sunskyx AI - Version 2.3"
#property link      "https://sunskyx.ai"
#property version   "2.30"
#property strict
#property description "Advanced multi-layer intelligence with institutional-grade risk management"
#property description "v2.3: Enhanced Dashboard & Multi-Chart Reporting System"

#include <Trade\Trade.mqh>

//+------------------------------------------------------------------+
//| ENUMS FOR MARKET CLASSIFICATION                                   |
//+------------------------------------------------------------------+
enum ENUM_MARKET_REGIME {
   REGIME_TRENDING_UP,      // Strong Uptrend
   REGIME_TRENDING_DOWN,    // Strong Downtrend
   REGIME_RANGING,          // Range-bound
   REGIME_VOLATILE,         // High Volatility
   REGIME_LOW_VOLATILITY,   // Low Volatility
   REGIME_UNDEFINED         // Undefined
};

enum ENUM_TRAILING_MODE {
   TRAILING_ATR,           // ATR-based trailing
   TRAILING_STRUCTURE,     // Structure-based
   TRAILING_FIBONACCI      // Fibonacci-based
};

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - RISK & MONEY MANAGEMENT                        |
//+------------------------------------------------------------------+
input group "===== RISK & MONEY MANAGEMENT ====="
input double   RiskPercent = 2.0;                    // Risk per trade (%)
input bool     UseEquityForRisk = false;             // Use Equity instead of Balance
input double   MinLotSize = 0.01;                    // Minimum lot size
input double   MaxLotSize = 10.0;                    // Maximum lot size
input double   RiskRewardRatio = 2.0;                // Minimum Risk:Reward
input double   MaxDailyLossPercent = 5.0;            // Max daily loss (%)
input double   MaxDrawdownPercent = 15.0;            // Max drawdown protection (%)
input double   MinEquity = 10.0;                     // Minimum equity to trade

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - TREND & REGIME DETECTION                       |
//+------------------------------------------------------------------+
input group "===== TREND & MARKET REGIME ====="
input int      FastMA_Period = 20;                   // Fast MA Period
input int      MediumMA_Period = 50;                 // Medium MA Period
input int      LongMA_Period = 200;                  // Long MA Period
input ENUM_MA_METHOD MA_Method = MODE_EMA;           // MA Method
input ENUM_APPLIED_PRICE MA_Price = PRICE_CLOSE;     // MA Applied Price
input bool     UseHigherTFConfirmation = true;       // Use Higher TF Confirmation
input ENUM_TIMEFRAMES HigherTF = PERIOD_H4;          // Higher Timeframe
input bool     UseADXFilter = true;                  // Use ADX Trend Filter
input int      ADX_Period = 14;                      // ADX Period
input double   ADX_Threshold = 25.0;                 // ADX Minimum (trend strength)

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - MOMENTUM INDICATORS                            |
//+------------------------------------------------------------------+
input group "===== MOMENTUM INDICATORS ====="
input int      RSI_Period = 14;                      // RSI Period
input double   RSI_Oversold = 30.0;                  // RSI Oversold
input double   RSI_Overbought = 70.0;                // RSI Overbought
input bool     UseAdaptiveRSI = true;                // Use Adaptive RSI Thresholds
input int      MACD_Fast = 12;                       // MACD Fast EMA
input int      MACD_Slow = 26;                       // MACD Slow EMA
input int      MACD_Signal = 9;                      // MACD Signal
input int      Stoch_K = 5;                          // Stochastic %K
input int      Stoch_D = 3;                          // Stochastic %D
input int      Stoch_Slowing = 3;                    // Stochastic Slowing
input double   Stoch_Oversold = 20.0;                // Stochastic Oversold
input double   Stoch_Overbought = 80.0;              // Stochastic Overbought

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - VOLATILITY                                     |
//+------------------------------------------------------------------+
input group "===== VOLATILITY MANAGEMENT ====="
input int      ATR_Period = 14;                      // ATR Period
input double   ATR_Multiplier_SL = 2.0;              // ATR Multiplier for SL
input double   MinATR_Filter = 0.0;                  // Min ATR filter (0=off)
input double   MaxATR_Filter = 0.0;                  // Max ATR filter (0=off)
input bool     UseVolatilityRegime = true;           // Classify volatility regime

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - ADVANCED FIBONACCI                             |
//+------------------------------------------------------------------+
input group "===== ADVANCED FIBONACCI v2 ====="
input bool     UseFibonacci = true;                  // Enable Fibonacci
input int      FiboSwingBars = 10;                   // Swing detection bars
input bool     UseMultiSwing = true;                 // Multi-swing detection
input double   FiboEntryMin = 38.2;                  // Entry zone min (%)
input double   FiboEntryMax = 61.8;                  // Entry zone max (%)
input bool     UseFiboConfluence = true;             // Detect confluence zones
input bool     UseMultiTargetTP = true;              // Multi-target TP ladder
input double   FiboTP1 = 127.2;                      // TP1 Extension (%)
input double   FiboTP2 = 161.8;                      // TP2 Extension (%)
input double   FiboTP3 = 261.8;                      // TP3 Runner (%)
input bool     AutoInvalidateFibo = true;            // Auto-invalidate on break
input bool     DrawFibonacci = true;                 // Draw Fibonacci

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - INSTITUTIONAL PRICE ACTION                     |
//+------------------------------------------------------------------+
input group "===== INSTITUTIONAL PRICE ACTION ====="
input bool     UseInsideBar = true;                  // Inside Bar breakout
input bool     UsePinBar = true;                     // Pin Bar detection
input bool     UseLiquiditySweep = true;             // Liquidity sweep detection
input bool     UseBOS_CHoCH = true;                  // BOS / CHoCH detection
input bool     UseCandleStrength = true;             // Candle strength scoring
input double   MinCandleStrength = 60.0;             // Min candle strength (0-100)
input bool     UseEngulfing = true;                  // Engulfing patterns
input bool     UseHammer = true;                     // Hammer patterns

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - DIVERGENCE v2                                  |
//+------------------------------------------------------------------+
input group "===== ADVANCED DIVERGENCE ====="
input bool     UseDivergence = true;                 // Enable divergence
input bool     UseHiddenDivergence = true;           // Hidden divergence
input int      DivergenceLookback = 50;              // Lookback bars
input double   MinDivergenceStrength = 60.0;         // Min strength (0-100)
input bool     RequireHTFAlignment = true;           // Require HTF alignment

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - SMART SCORING v2                               |
//+------------------------------------------------------------------+
input group "===== SMART SIGNAL SCORING v2 ====="
input double   MinSignalScore = 45.0;                // Min signal score (0-100) - Optimized for balance
input double   TrendWeight = 20.0;                   // Trend alignment weight (%)
input double   FibonacciWeight = 15.0;               // Fibonacci weight (%)
input double   PriceActionWeight = 20.0;             // Price action weight (%)
input double   MomentumWeight = 15.0;                // Momentum weight (%)
input double   DivergenceWeight = 10.0;              // Divergence weight (%)
input double   VolatilityWeight = 10.0;              // Volatility weight (%)
input double   QualityWeight = 10.0;                 // Spread/session weight (%)

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - ADVANCED TRADE MANAGEMENT                      |
//+------------------------------------------------------------------+
input group "===== ADVANCED TRADE MANAGEMENT v2 ====="
input bool     UseMultiStageBreakeven = true;        // Multi-stage breakeven
input double   Breakeven1_Pips = 15.0;               // Stage 1 trigger (pips)
input double   Breakeven1_Offset = 3.0;              // Stage 1 offset (pips)
input double   Breakeven2_Pips = 30.0;               // Stage 2 trigger (pips)
input double   Breakeven2_Offset = 10.0;             // Stage 2 offset (pips)
input bool     UseSmartTrailing = true;              // Smart trailing stop
input ENUM_TRAILING_MODE TrailingMode = TRAILING_ATR; // Trailing mode
input double   TrailingStart = 30.0;                 // Start trailing (pips)
input double   TrailingDistance = 20.0;              // Trailing distance (pips)
input bool     UsePartialTP = true;                  // Partial position close
input double   TP1_ClosePercent = 50.0;              // TP1: Close % of position
input double   TP2_ClosePercent = 30.0;              // TP2: Close % of position
input bool     UseTimeBasedExit = true;              // Time-based exit
input int      MaxTradeHours = 48;                   // Max trade duration (hours)
input bool     UseVolatilitySpikeExit = true;        // Emergency volatility exit
input double   VolatilitySpikeMultiplier = 3.0;      // ATR spike threshold

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - SAFETY & FILTERS                               |
//+------------------------------------------------------------------+
input group "===== SAFETY & FILTERS ====="
input int      MaxOpenTrades = 3;                    // Max open positions
input int      MaxTradesPerSymbol = 1;               // Max per symbol
input double   MaxSpreadPips = 3.0;                  // Max spread (pips)
input bool     UseAdaptiveSpread = true;             // Adaptive spread filter
input bool     UseTimeFilter = false;                // Time filter
input int      StartHour = 0;                        // Start hour
input int      EndHour = 23;                         // End hour
input bool     TradeMon = true;                      // Monday
input bool     TradeTue = true;                      // Tuesday
input bool     TradeWed = true;                      // Wednesday
input bool     TradeThu = true;                      // Thursday
input bool     TradeFri = true;                      // Friday
input bool     NewsSafeMode = false;                 // News safe mode

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - VISUALIZATION & LOGGING                        |
//+------------------------------------------------------------------+
input group "===== VISUALIZATION & LOGGING ====="
input bool     ShowDashboard = true;                 // Show on-chart dashboard
input bool     ShowDetailedScores = true;            // Show detailed score breakdown
input bool     ShowTradeReadiness = true;            // Show % to trade threshold
input bool     ShowSignalQuality = true;             // Show signal quality
input bool     ShowFibonacciLevels = true;           // Show Fibonacci
input bool     ShowEntryMarkers = true;              // Show entry markers
input color    DashboardColor = clrDodgerBlue;       // Dashboard color
input bool     EnableEnhancedLogging = true;         // Enhanced CSV logging
input bool     GenerateHTMLReport = true;            // Generate HTML report
input bool     GenerateStatusCSV = true;             // Generate status CSV
input int      ReportUpdateSeconds = 60;             // Report update interval (seconds)
input bool     EnableDebugMode = false;              // Debug mode

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - GENERAL                                        |
//+------------------------------------------------------------------+
input group "===== GENERAL SETTINGS ====="
input int      MagicNumber = 777999;                 // Magic Number
input string   TradeComment = "SunskyxAI_v2";        // Trade Comment
input int      Slippage = 10;                        // Max Slippage

//+------------------------------------------------------------------+
//| GLOBAL VARIABLES                                                  |
//+------------------------------------------------------------------+
CTrade trade;

// Indicator Handles
int handleFastMA, handleMediumMA, handleLongMA;
int handleRSI, handleMACD, handleStoch, handleATR, handleADX;
int handleHTF_FastMA, handleHTF_MediumMA;

// Buffers
double fastMA[], mediumMA[], longMA[];
double rsiValues[], macdMain[], macdSignal[], macdHist[];
double stochMain[], stochSignal[];
double atrValues[];
double adxMain[], adxPlus[], adxMinus[];
double htfFastMA[], htfMediumMA[];

// Market Regime
ENUM_MARKET_REGIME currentRegime = REGIME_UNDEFINED;
double directionalBias = 0.0; // -100 to +100

// Enhanced Fibonacci Structure
struct FibonacciLevel {
   // Primary swing
   double high;
   double low;
   datetime timeHigh;
   datetime timeLow;
   bool isValid;
   bool isBullish;
   
   // Fibonacci levels
   double level_0;
   double level_236;
   double level_382;
   double level_500;
   double level_618;
   double level_786;
   double level_1000;
   double level_1272;  // TP1
   double level_1618;  // TP2
   double level_2618;  // TP3
   
   // Secondary swing (for confluence)
   double secondaryHigh;
   double secondaryLow;
   bool hasSecondary;
   
   // Confluence zones
   double confluenceZone1_Min;
   double confluenceZone1_Max;
   bool hasConfluence;
   
   // Invalidation level
   double invalidationLevel;
   bool isInvalidated;
};
FibonacciLevel currentFibo;

// Price Action Structures
struct CandleInfo {
   double open;
   double high;
   double low;
   double close;
   double body;
   double upperShadow;
   double lowerShadow;
   double totalRange;
   double strength; // 0-100
   bool isBullish;
};

struct SwingPoint {
   double price;
   datetime time;
   int index;
   bool isHigh;
};

// Divergence Structure
struct DivergenceInfo {
   bool bullishRegular;
   bool bearishRegular;
   bool bullishHidden;
   bool bearishHidden;
   double strength; // 0-100
   bool htfAligned;
};

// Signal Scoring
struct SignalScore {
   double trendScore;
   double fibonacciScore;
   double priceActionScore;
   double momentumScore;
   double divergenceScore;
   double volatilityScore;
   double qualityScore;
   double totalScore; // Weighted average 0-100
   string reason;
};

// Trade Management
struct TradeManagement {
   bool breakeven1Reached;
   bool breakeven2Reached;
   bool trailingActive;
   bool tp1Closed;
   bool tp2Closed;
   datetime openTime;
};

// Risk Management
double dailyStartBalance = 0;
double peakEquity = 0;
datetime lastTradeDate = 0;
int todayTradeCount = 0;

// Logging
int logFileHandle = INVALID_HANDLE;
string logFileName = "";
int statusFileHandle = INVALID_HANDLE;
int htmlReportHandle = INVALID_HANDLE;
datetime lastReportUpdate = 0;

// Dashboard
string dashboardObjectPrefix = "SunskyxAI_v2_";

// Last signal score (for dashboard)
SignalScore lastSignalScore;

//+------------------------------------------------------------------+
//| Get Best Order Filling Type for Symbol                           |
//+------------------------------------------------------------------+
ENUM_ORDER_TYPE_FILLING GetOrderFillingType(string symbol)
{
   // Get symbol filling modes
   int filling = (int)SymbolInfoInteger(symbol, SYMBOL_FILLING_MODE);
   
   // Check what filling types are supported
   if((filling & SYMBOL_FILLING_IOC) == SYMBOL_FILLING_IOC) {
      return ORDER_FILLING_IOC;  // Immediate or Cancel (most compatible)
   }
   else if((filling & SYMBOL_FILLING_FOK) == SYMBOL_FILLING_FOK) {
      return ORDER_FILLING_FOK;  // Fill or Kill
   }
   else {
      return ORDER_FILLING_RETURN;  // Return execution
   }
}

//+------------------------------------------------------------------+
//| Expert initialization function                                    |
//+------------------------------------------------------------------+
int OnInit()
{
   // Initialize trade object
   trade.SetExpertMagicNumber(MagicNumber);
   trade.SetDeviationInPoints(Slippage);
   
   // Auto-detect best filling type for the symbol
   ENUM_ORDER_TYPE_FILLING filling = GetOrderFillingType(_Symbol);
   trade.SetTypeFilling(filling);
   
   trade.SetAsyncMode(false);
   trade.LogLevel(LOG_LEVEL_ERRORS);
   
   string fillingType = "";
   if(filling == ORDER_FILLING_FOK) fillingType = "FOK";
   else if(filling == ORDER_FILLING_IOC) fillingType = "IOC";
   else fillingType = "RETURN";
   
   if(EnableDebugMode) {
      Print("📋 Order Filling Type: ", fillingType);
   }
   
   // Initialize indicators - current timeframe
   handleFastMA = iMA(_Symbol, _Period, FastMA_Period, 0, MA_Method, MA_Price);
   handleMediumMA = iMA(_Symbol, _Period, MediumMA_Period, 0, MA_Method, MA_Price);
   handleLongMA = iMA(_Symbol, _Period, LongMA_Period, 0, MA_Method, MA_Price);
   handleRSI = iRSI(_Symbol, _Period, RSI_Period, PRICE_CLOSE);
   handleMACD = iMACD(_Symbol, _Period, MACD_Fast, MACD_Slow, MACD_Signal, PRICE_CLOSE);
   handleStoch = iStochastic(_Symbol, _Period, Stoch_K, Stoch_D, Stoch_Slowing, MODE_SMA, STO_LOWHIGH);
   handleATR = iATR(_Symbol, _Period, ATR_Period);
   
   if(UseADXFilter)
      handleADX = iADX(_Symbol, _Period, ADX_Period);
   
   // Higher timeframe indicators
   if(UseHigherTFConfirmation) {
      handleHTF_FastMA = iMA(_Symbol, HigherTF, FastMA_Period, 0, MA_Method, MA_Price);
      handleHTF_MediumMA = iMA(_Symbol, HigherTF, MediumMA_Period, 0, MA_Method, MA_Price);
   }
   
   // Validate handles
   if(handleFastMA == INVALID_HANDLE || handleMediumMA == INVALID_HANDLE || 
      handleLongMA == INVALID_HANDLE || handleRSI == INVALID_HANDLE ||
      handleMACD == INVALID_HANDLE || handleStoch == INVALID_HANDLE || 
      handleATR == INVALID_HANDLE) {
      Print("❌ Error creating indicator handles!");
      return(INIT_FAILED);
   }
   
   // Set arrays as series
   ArraySetAsSeries(fastMA, true);
   ArraySetAsSeries(mediumMA, true);
   ArraySetAsSeries(longMA, true);
   ArraySetAsSeries(rsiValues, true);
   ArraySetAsSeries(macdMain, true);
   ArraySetAsSeries(macdSignal, true);
   ArraySetAsSeries(macdHist, true);
   ArraySetAsSeries(stochMain, true);
   ArraySetAsSeries(stochSignal, true);
   ArraySetAsSeries(atrValues, true);
   ArraySetAsSeries(adxMain, true);
   ArraySetAsSeries(adxPlus, true);
   ArraySetAsSeries(adxMinus, true);
   ArraySetAsSeries(htfFastMA, true);
   ArraySetAsSeries(htfMediumMA, true);
   
   // Initialize risk management
   dailyStartBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   peakEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   lastTradeDate = TimeCurrent();
   
   // Initialize Fibonacci
   currentFibo.isValid = false;
   currentFibo.isInvalidated = false;
   
   // Initialize logging
   if(EnableEnhancedLogging) {
      logFileName = "SunskyxAI_v2_" + _Symbol + "_" + TimeToString(TimeCurrent(), TIME_DATE) + ".csv";
      logFileHandle = FileOpen(logFileName, FILE_WRITE|FILE_CSV|FILE_COMMON, ",");
      if(logFileHandle != INVALID_HANDLE) {
         FileWrite(logFileHandle, "Timestamp", "Action", "Symbol", "Type", "Lots", "Price", 
                  "SL", "TP", "SignalScore", "Regime", "Reason", "Profit", "Balance", "Comment");
      }
   }
   
   // Initialize status CSV
   if(GenerateStatusCSV) {
      InitializeStatusCSV();
   }
   
   // Initialize HTML report
   if(GenerateHTMLReport) {
      InitializeHTMLReport();
   }
   
   // Create dashboard
   if(ShowDashboard) {
      CreateEnhancedDashboard();
   }
   
   Print("✅ SunskyxAI FiboPro v2.3 initialized successfully");
   Print("🎯 Target: 70-90% win rate | Risk: ", RiskPercent, "% | RR: 1:", RiskRewardRatio);
   Print("📊 Optimized: MinSignalScore=45 for balanced quality & frequency");
   Print("📈 Enhanced Dashboard: Real-time scores & multi-chart reporting");
   
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   // Release indicator handles
   if(handleFastMA != INVALID_HANDLE) IndicatorRelease(handleFastMA);
   if(handleMediumMA != INVALID_HANDLE) IndicatorRelease(handleMediumMA);
   if(handleLongMA != INVALID_HANDLE) IndicatorRelease(handleLongMA);
   if(handleRSI != INVALID_HANDLE) IndicatorRelease(handleRSI);
   if(handleMACD != INVALID_HANDLE) IndicatorRelease(handleMACD);
   if(handleStoch != INVALID_HANDLE) IndicatorRelease(handleStoch);
   if(handleATR != INVALID_HANDLE) IndicatorRelease(handleATR);
   if(handleADX != INVALID_HANDLE) IndicatorRelease(handleADX);
   if(handleHTF_FastMA != INVALID_HANDLE) IndicatorRelease(handleHTF_FastMA);
   if(handleHTF_MediumMA != INVALID_HANDLE) IndicatorRelease(handleHTF_MediumMA);
   
   // Clean up chart objects
   DeleteAllChartObjects();
   
   // Close log file
   if(logFileHandle != INVALID_HANDLE) {
      FileClose(logFileHandle);
      logFileHandle = INVALID_HANDLE;
   }
   
   Print("SunskyxAI FiboPro v2 deinitialized. Reason: ", reason);
}

//+------------------------------------------------------------------+
//| Expert tick function                                              |
//+------------------------------------------------------------------+
void OnTick()
{
   // Check if new bar
   static datetime lastBar = 0;
   datetime currentBar = iTime(_Symbol, _Period, 0);
   
   if(currentBar == lastBar) {
      // Update dashboard on every tick if shown
      if(ShowDashboard) UpdateDashboard();
      return;
   }
   lastBar = currentBar;
   
   // Reset daily tracking
   CheckDailyReset();
   
   // Perform safety checks
   if(!PassSafetyChecks()) return;
   
   // Update all indicators
   if(!UpdateIndicators()) return;
   
   // Classify market regime
   ClassifyMarketRegime();
   
   // Update Fibonacci levels
   if(UseFibonacci) {
      UpdateFibonacciSystem();
   }
   
   // Manage existing positions
   ManageAllPositions();
   
   // Update dashboard
   if(ShowDashboard) UpdateDashboard();
   
   // Check if can open new positions
   if(CountOpenPositions() >= MaxOpenTrades) return;
   if(CountPositionsForSymbol(_Symbol) >= MaxTradesPerSymbol) return;
   
   // Analyze market and get signal
   SignalScore signal = AnalyzeMarketAdvanced();
   
   // Store last signal for dashboard
   lastSignalScore = signal;
   
   // Update reports periodically
   if(GenerateHTMLReport || GenerateStatusCSV) {
      if(TimeCurrent() - lastReportUpdate >= ReportUpdateSeconds) {
         UpdateReports(signal);
         lastReportUpdate = TimeCurrent();
      }
   }
   
   // Execute trades based on signal quality
   if(signal.totalScore >= MinSignalScore) {
      if(signal.totalScore > 0 && directionalBias > 0) {
         OpenBuyTrade(signal);
      }
      else if(signal.totalScore > 0 && directionalBias < 0) {
         OpenSellTrade(signal);
      }
   }
}

//+------------------------------------------------------------------+
//| Update all indicator buffers                                      |
//+------------------------------------------------------------------+
bool UpdateIndicators()
{
   // Copy current timeframe indicators
   if(CopyBuffer(handleFastMA, 0, 0, 50, fastMA) < 50) return false;
   if(CopyBuffer(handleMediumMA, 0, 0, 50, mediumMA) < 50) return false;
   if(CopyBuffer(handleLongMA, 0, 0, 50, longMA) < 50) return false;
   if(CopyBuffer(handleRSI, 0, 0, 100, rsiValues) < 100) return false;
   if(CopyBuffer(handleMACD, 0, 0, 50, macdMain) < 50) return false;
   if(CopyBuffer(handleMACD, 1, 0, 50, macdSignal) < 50) return false;
   if(CopyBuffer(handleMACD, 2, 0, 50, macdHist) < 50) return false;
   if(CopyBuffer(handleStoch, 0, 0, 50, stochMain) < 50) return false;
   if(CopyBuffer(handleStoch, 1, 0, 50, stochSignal) < 50) return false;
   if(CopyBuffer(handleATR, 0, 0, 50, atrValues) < 50) return false;
   
   if(UseADXFilter) {
      if(CopyBuffer(handleADX, 0, 0, 50, adxMain) < 50) return false;
      if(CopyBuffer(handleADX, 1, 0, 50, adxPlus) < 50) return false;
      if(CopyBuffer(handleADX, 2, 0, 50, adxMinus) < 50) return false;
   }
   
   if(UseHigherTFConfirmation) {
      if(CopyBuffer(handleHTF_FastMA, 0, 0, 10, htfFastMA) < 10) return false;
      if(CopyBuffer(handleHTF_MediumMA, 0, 0, 10, htfMediumMA) < 10) return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Classify Market Regime                                            |
//+------------------------------------------------------------------+
void ClassifyMarketRegime()
{
   double close = iClose(_Symbol, _Period, 1);
   double atr = atrValues[0];
   double avgATR = 0;
   
   // Calculate average ATR
   for(int i = 0; i < 20; i++) {
      avgATR += atrValues[i];
   }
   avgATR /= 20.0;
   
   // Volatility classification
   double volatilityRatio = atr / avgATR;
   bool highVolatility = volatilityRatio > 1.5;
   bool lowVolatility = volatilityRatio < 0.6;
   
   // Trend analysis
   bool fastAboveMedium = fastMA[0] > mediumMA[0];
   bool mediumAboveLong = mediumMA[0] > longMA[0];
   bool fastBelowMedium = fastMA[0] < mediumMA[0];
   bool mediumBelowLong = mediumMA[0] < longMA[0];
   
   // ADX trend strength
   double adxValue = UseADXFilter ? adxMain[0] : 30.0;
   bool strongTrend = adxValue > ADX_Threshold;
   
   // MA slope analysis
   double fastSlope = (fastMA[0] - fastMA[5]) / 5.0;
   double mediumSlope = (mediumMA[0] - mediumMA[5]) / 5.0;
   
   // Calculate directional bias (-100 to +100)
   directionalBias = 0;
   
   if(fastAboveMedium) directionalBias += 25;
   if(mediumAboveLong) directionalBias += 25;
   if(close > longMA[0]) directionalBias += 20;
   if(fastSlope > 0) directionalBias += 15;
   if(mediumSlope > 0) directionalBias += 15;
   
   if(fastBelowMedium) directionalBias -= 25;
   if(mediumBelowLong) directionalBias -= 25;
   if(close < longMA[0]) directionalBias -= 20;
   if(fastSlope < 0) directionalBias -= 15;
   if(mediumSlope < 0) directionalBias -= 15;
   
   // Classify regime
   if(lowVolatility) {
      currentRegime = REGIME_LOW_VOLATILITY;
   }
   else if(highVolatility && !strongTrend) {
      currentRegime = REGIME_VOLATILE;
   }
   else if(strongTrend && directionalBias > 50) {
      currentRegime = REGIME_TRENDING_UP;
   }
   else if(strongTrend && directionalBias < -50) {
      currentRegime = REGIME_TRENDING_DOWN;
   }
   else if(!strongTrend && MathAbs(directionalBias) < 30) {
      currentRegime = REGIME_RANGING;
   }
   else {
      currentRegime = REGIME_UNDEFINED;
   }
   
   if(EnableDebugMode) {
      Print("📊 Regime: ", EnumToString(currentRegime), " | Bias: ", directionalBias, 
            " | ADX: ", adxValue, " | Vol Ratio: ", volatilityRatio);
   }
}

//+------------------------------------------------------------------+
//| Advanced Market Analysis with Signal Scoring                      |
//+------------------------------------------------------------------+
SignalScore AnalyzeMarketAdvanced()
{
   SignalScore score;
   score.trendScore = 0;
   score.fibonacciScore = 0;
   score.priceActionScore = 0;
   score.momentumScore = 0;
   score.divergenceScore = 0;
   score.volatilityScore = 0;
   score.qualityScore = 0;
   score.totalScore = 0;
   score.reason = "";
   
   double close = iClose(_Symbol, _Period, 1);
   
   // 1. TREND SCORE (0-100)
   score.trendScore = CalculateTrendScore();
   
   // 2. FIBONACCI SCORE (0-100)
   if(UseFibonacci && currentFibo.isValid && !currentFibo.isInvalidated) {
      score.fibonacciScore = CalculateFibonacciScore(close);
   }
   
   // 3. PRICE ACTION SCORE (0-100)
   score.priceActionScore = CalculatePriceActionScore();
   
   // 4. MOMENTUM SCORE (0-100)
   score.momentumScore = CalculateMomentumScore();
   
   // 5. DIVERGENCE SCORE (0-100)
   if(UseDivergence) {
      DivergenceInfo div = DetectDivergences();
      score.divergenceScore = div.strength;
      if(directionalBias > 0 && (div.bullishRegular || div.bullishHidden)) {
         score.divergenceScore *= 1.2; // Bonus for aligned divergence
      }
      if(directionalBias < 0 && (div.bearishRegular || div.bearishHidden)) {
         score.divergenceScore *= 1.2;
      }
      score.divergenceScore = MathMin(score.divergenceScore, 100.0);
   }
   
   // 6. VOLATILITY SCORE (0-100)
   score.volatilityScore = CalculateVolatilityScore();
   
   // 7. QUALITY SCORE (spread, session, regime) (0-100)
   score.qualityScore = CalculateQualityScore();
   
   // Calculate weighted total score
   score.totalScore = 
      (score.trendScore * TrendWeight +
       score.fibonacciScore * FibonacciWeight +
       score.priceActionScore * PriceActionWeight +
       score.momentumScore * MomentumWeight +
       score.divergenceScore * DivergenceWeight +
       score.volatilityScore * VolatilityWeight +
       score.qualityScore * QualityWeight) / 100.0;
   
   // Build reason string
   score.reason = StringFormat("T:%.0f F:%.0f PA:%.0f M:%.0f D:%.0f V:%.0f Q:%.0f", 
                               score.trendScore, score.fibonacciScore, score.priceActionScore,
                               score.momentumScore, score.divergenceScore, 
                               score.volatilityScore, score.qualityScore);
   
   if(EnableDebugMode && score.totalScore > 50) {
      Print("📈 Signal Score: ", score.totalScore, " | ", score.reason);
   }
   
   return score;
}

//+------------------------------------------------------------------+
//| Calculate Trend Score                                             |
//+------------------------------------------------------------------+
double CalculateTrendScore()
{
   double score = 0;
   double close = iClose(_Symbol, _Period, 1);
   
   // MA alignment (40 points)
   if(directionalBias > 70) score += 40;
   else if(directionalBias > 40) score += 30;
   else if(directionalBias > 20) score += 20;
   else if(directionalBias < -70) score += 40;
   else if(directionalBias < -40) score += 30;
   else if(directionalBias < -20) score += 20;
   
   // ADX strength (30 points)
   if(UseADXFilter) {
      double adx = adxMain[0];
      if(adx > 40) score += 30;
      else if(adx > 30) score += 20;
      else if(adx > ADX_Threshold) score += 10;
   }
   else {
      score += 20; // Default if not using ADX
   }
   
   // HTF confirmation (30 points)
   if(UseHigherTFConfirmation) {
      bool htfBullish = htfFastMA[0] > htfMediumMA[0];
      bool htfBearish = htfFastMA[0] < htfMediumMA[0];
      
      if((htfBullish && directionalBias > 0) || (htfBearish && directionalBias < 0)) {
         score += 30;
      }
      else if((htfBullish && directionalBias < -30) || (htfBearish && directionalBias > 30)) {
         score -= 20; // Penalty for conflicting HTF
      }
   }
   else {
      score += 15; // Partial points if not using HTF
   }
   
   return MathMax(0, MathMin(100, score));
}

//+------------------------------------------------------------------+
//| Calculate Fibonacci Score                                         |
//+------------------------------------------------------------------+
double CalculateFibonacciScore(double price)
{
   double score = 0;
   
   if(!currentFibo.isValid || currentFibo.isInvalidated) return 0;
   
   bool inGoldenZone = false;
   
   if(currentFibo.isBullish) {
      // Bullish retracement: looking for buy
      inGoldenZone = (price >= currentFibo.level_382 && price <= currentFibo.level_618);
      
      if(inGoldenZone) {
         score += 60;
         // Closer to 61.8% = better
         double distanceTo618 = MathAbs(price - currentFibo.level_618);
         double zoneSize = currentFibo.level_618 - currentFibo.level_382;
         score += 20 * (1.0 - distanceTo618 / zoneSize);
      }
      else if(price >= currentFibo.level_236 && price < currentFibo.level_382) {
         score += 30; // Shallow retracement
      }
      else if(price > currentFibo.level_618 && price <= currentFibo.level_786) {
         score += 40; // Deep retracement
      }
   }
   else {
      // Bearish retracement: looking for sell
      inGoldenZone = (price <= currentFibo.level_382 && price >= currentFibo.level_618);
      
      if(inGoldenZone) {
         score += 60;
         double distanceTo618 = MathAbs(price - currentFibo.level_618);
         double zoneSize = currentFibo.level_382 - currentFibo.level_618;
         score += 20 * (1.0 - distanceTo618 / zoneSize);
      }
      else if(price <= currentFibo.level_236 && price > currentFibo.level_382) {
         score += 30;
      }
      else if(price < currentFibo.level_618 && price >= currentFibo.level_786) {
         score += 40;
      }
   }
   
   // Confluence bonus
   if(UseFiboConfluence && currentFibo.hasConfluence) {
      if(price >= currentFibo.confluenceZone1_Min && price <= currentFibo.confluenceZone1_Max) {
         score += 20;
      }
   }
   
   return MathMin(100, score);
}

//+------------------------------------------------------------------+
//| Calculate Price Action Score                                      |
//+------------------------------------------------------------------+
double CalculatePriceActionScore()
{
   double score = 0;
   
   // Get candle info
   CandleInfo candle = GetCandleInfo(1);
   
   // Candle strength (30 points)
   if(UseCandleStrength && candle.strength >= MinCandleStrength) {
      score += 30 * (candle.strength / 100.0);
   }
   
   // Patterns (70 points max)
   if(UseEngulfing) {
      if(DetectBullishEngulfing() && directionalBias > 0) score += 25;
      if(DetectBearishEngulfing() && directionalBias < 0) score += 25;
   }
   
   if(UseHammer) {
      if(DetectHammer() && directionalBias > 0) score += 20;
      if(DetectShootingStar() && directionalBias < 0) score += 20;
   }
   
   if(UsePinBar) {
      int pinBar = DetectPinBar();
      if(pinBar == 1 && directionalBias > 0) score += 25; // Bullish pin
      if(pinBar == -1 && directionalBias < 0) score += 25; // Bearish pin
   }
   
   if(UseInsideBar) {
      if(DetectInsideBar()) score += 15; // Inside bar breakout pending
   }
   
   if(UseBOS_CHoCH) {
      int structure = DetectStructureBreak();
      if(structure == 1 && directionalBias > 0) score += 20; // BOS up
      if(structure == -1 && directionalBias < 0) score += 20; // BOS down
   }
   
   if(UseLiquiditySweep) {
      int sweep = DetectLiquiditySweep();
      if(sweep == 1 && directionalBias > 0) score += 15;
      if(sweep == -1 && directionalBias < 0) score += 15;
   }
   
   return MathMin(100, score);
}

//+------------------------------------------------------------------+
//| Calculate Momentum Score                                          |
//+------------------------------------------------------------------+
double CalculateMomentumScore()
{
   double score = 0;
   
   // RSI analysis (35 points)
   double rsi = rsiValues[0];
   double rsiSlope = rsiValues[0] - rsiValues[3];
   
   if(directionalBias > 0) {
      // Looking for buy
      if(rsi < RSI_Oversold && rsiSlope > 0) score += 35;
      else if(rsi < 50 && rsiSlope > 0) score += 25;
      else if(rsi > 50 && rsi < 60) score += 15;
   }
   else if(directionalBias < 0) {
      // Looking for sell
      if(rsi > RSI_Overbought && rsiSlope < 0) score += 35;
      else if(rsi > 50 && rsiSlope < 0) score += 25;
      else if(rsi < 50 && rsi > 40) score += 15;
   }
   
   // MACD analysis (35 points)
   bool macdBullish = macdMain[0] > macdSignal[0];
   bool macdCross = (macdMain[0] > macdSignal[0] && macdMain[1] <= macdSignal[1]) ||
                    (macdMain[0] < macdSignal[0] && macdMain[1] >= macdSignal[1]);
   double histAccel = macdHist[0] - macdHist[1];
   
   if(directionalBias > 0) {
      if(macdCross && macdBullish) score += 35;
      else if(macdBullish && histAccel > 0) score += 25;
      else if(macdBullish) score += 15;
   }
   else if(directionalBias < 0) {
      if(macdCross && !macdBullish) score += 35;
      else if(!macdBullish && histAccel < 0) score += 25;
      else if(!macdBullish) score += 15;
   }
   
   // Stochastic (30 points)
   if(directionalBias > 0) {
      if(stochMain[0] < Stoch_Oversold) score += 30;
      else if(stochMain[0] < 50) score += 15;
   }
   else if(directionalBias < 0) {
      if(stochMain[0] > Stoch_Overbought) score += 30;
      else if(stochMain[0] > 50) score += 15;
   }
   
   return MathMin(100, score);
}

//+------------------------------------------------------------------+
//| Calculate Volatility Score                                        |
//+------------------------------------------------------------------+
double CalculateVolatilityScore()
{
   double score = 50; // Neutral start
   
   double atr = atrValues[0];
   double avgATR = 0;
   for(int i = 0; i < 20; i++) avgATR += atrValues[i];
   avgATR /= 20.0;
   
   double volRatio = atr / avgATR;
   
   // Optimal volatility range: 0.8 - 1.5
   if(volRatio >= 0.8 && volRatio <= 1.5) {
      score = 100;
   }
   else if(volRatio > 1.5 && volRatio < 2.0) {
      score = 70; // Elevated but acceptable
   }
   else if(volRatio < 0.8 && volRatio > 0.5) {
      score = 60; // Low but tradable
   }
   else if(volRatio >= 2.0) {
      score = 30; // Too volatile
   }
   else {
      score = 40; // Too quiet
   }
   
   // Regime penalty
   if(currentRegime == REGIME_VOLATILE) score *= 0.7;
   if(currentRegime == REGIME_LOW_VOLATILITY) score *= 0.8;
   
   return MathMin(100, score);
}

//+------------------------------------------------------------------+
//| Calculate Quality Score (Spread, Session, Regime)                 |
//+------------------------------------------------------------------+
double CalculateQualityScore()
{
   double score = 0;
   
   // Spread quality (40 points)
   double spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD) * _Point;
   double spreadPips = spread / _Point / 10.0;
   double avgSpread = MaxSpreadPips / 2.0;
   
   if(spreadPips <= avgSpread) score += 40;
   else if(spreadPips <= MaxSpreadPips) score += 20;
   else score += 0; // Too wide
   
   // Market session (30 points)
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   
   // Optimal trading hours (London + NY overlap)
   if(dt.hour >= 8 && dt.hour < 17) score += 30;
   else if(dt.hour >= 0 && dt.hour < 8) score += 20;
   else score += 10;
   
   // Regime suitability (30 points)
   if(currentRegime == REGIME_TRENDING_UP || currentRegime == REGIME_TRENDING_DOWN) {
      score += 30;
   }
   else if(currentRegime == REGIME_RANGING) {
      score += 20;
   }
   else if(currentRegime == REGIME_VOLATILE) {
      score += 10;
   }
   else {
      score += 5;
   }
   
   return MathMin(100, score);
}

//+------------------------------------------------------------------+
//| Get Candle Information with Strength Scoring                      |
//+------------------------------------------------------------------+
CandleInfo GetCandleInfo(int shift)
{
   CandleInfo candle;
   candle.open = iOpen(_Symbol, _Period, shift);
   candle.high = iHigh(_Symbol, _Period, shift);
   candle.low = iLow(_Symbol, _Period, shift);
   candle.close = iClose(_Symbol, _Period, shift);
   
   candle.body = MathAbs(candle.close - candle.open);
   candle.upperShadow = candle.high - MathMax(candle.open, candle.close);
   candle.lowerShadow = MathMin(candle.open, candle.close) - candle.low;
   candle.totalRange = candle.high - candle.low;
   candle.isBullish = candle.close > candle.open;
   
   // Calculate candle strength (0-100)
   candle.strength = 0;
   
   if(candle.totalRange > 0) {
      // Body dominance (0-50)
      double bodyRatio = candle.body / candle.totalRange;
      candle.strength += bodyRatio * 50.0;
      
      // Size relative to ATR (0-30)
      double atr = atrValues[0];
      if(atr > 0) {
         double sizeRatio = MathMin(candle.totalRange / atr, 1.5) / 1.5;
         candle.strength += sizeRatio * 30.0;
      }
      
      // Close position (0-20)
      if(candle.isBullish) {
         double closePosition = (candle.close - candle.low) / candle.totalRange;
         candle.strength += closePosition * 20.0;
      }
      else {
         double closePosition = (candle.high - candle.close) / candle.totalRange;
         candle.strength += closePosition * 20.0;
      }
   }
   
   return candle;
}

//+------------------------------------------------------------------+
//| Detect Divergences (Regular + Hidden)                             |
//+------------------------------------------------------------------+
DivergenceInfo DetectDivergences()
{
   DivergenceInfo div;
   div.bullishRegular = false;
   div.bearishRegular = false;
   div.bullishHidden = false;
   div.bearishHidden = false;
   div.strength = 0;
   div.htfAligned = false;
   
   // Find swing points
   SwingPoint priceLow1, priceLow2, priceHigh1, priceHigh2;
   double rsiLow1 = 0, rsiLow2 = 0, rsiHigh1 = 0, rsiHigh2 = 0;
   
   // Detect bullish regular divergence
   priceLow1 = FindSwingLow(5, 5);
   priceLow2 = FindSwingLow(5, priceLow1.index + 5);
   
   if(priceLow1.index > 0 && priceLow2.index > 0) {
      rsiLow1 = rsiValues[priceLow1.index];
      rsiLow2 = rsiValues[priceLow2.index];
      
      // Regular bullish: price lower low, RSI higher low
      if(priceLow1.price < priceLow2.price && rsiLow1 > rsiLow2) {
         div.bullishRegular = true;
         div.strength += 50;
      }
      
      // Hidden bullish: price higher low, RSI lower low
      if(UseHiddenDivergence && priceLow1.price > priceLow2.price && rsiLow1 < rsiLow2) {
         div.bullishHidden = true;
         div.strength += 30;
      }
   }
   
   // Detect bearish regular divergence
   priceHigh1 = FindSwingHigh(5, 5);
   priceHigh2 = FindSwingHigh(5, priceHigh1.index + 5);
   
   if(priceHigh1.index > 0 && priceHigh2.index > 0) {
      rsiHigh1 = rsiValues[priceHigh1.index];
      rsiHigh2 = rsiValues[priceHigh2.index];
      
      // Regular bearish: price higher high, RSI lower high
      if(priceHigh1.price > priceHigh2.price && rsiHigh1 < rsiHigh2) {
         div.bearishRegular = true;
         div.strength += 50;
      }
      
      // Hidden bearish: price lower high, RSI higher high
      if(UseHiddenDivergence && priceHigh1.price < priceHigh2.price && rsiHigh1 > rsiHigh2) {
         div.bearishHidden = true;
         div.strength += 30;
      }
   }
   
   // Check HTF alignment
   if(RequireHTFAlignment && UseHigherTFConfirmation) {
      bool htfBullish = htfFastMA[0] > htfMediumMA[0];
      bool htfBearish = htfFastMA[0] < htfMediumMA[0];
      
      if((div.bullishRegular || div.bullishHidden) && htfBullish) div.htfAligned = true;
      if((div.bearishRegular || div.bearishHidden) && htfBearish) div.htfAligned = true;
      
      if(div.htfAligned) div.strength += 20;
   }
   else {
      div.htfAligned = true; // Not required, so always true
   }
   
   div.strength = MathMin(100, div.strength);
   
   return div;
}

//+------------------------------------------------------------------+
//| Detect Pin Bar Pattern                                            |
//+------------------------------------------------------------------+
int DetectPinBar()
{
   CandleInfo candle = GetCandleInfo(1);
   
   double tailSize = 0;
   bool isBullishPin = false;
   bool isBearishPin = false;
   
   // Bullish pin bar (long lower shadow)
   if(candle.lowerShadow > candle.body * 2.0 && 
      candle.upperShadow < candle.body * 0.3 &&
      candle.lowerShadow > candle.totalRange * 0.6) {
      
      // Check location: should be near support or fibonacci level
      double close = iClose(_Symbol, _Period, 1);
      if(close > mediumMA[1] || (UseFibonacci && currentFibo.isValid && 
         close >= currentFibo.level_618 && close <= currentFibo.level_786)) {
         isBullishPin = true;
      }
   }
   
   // Bearish pin bar (long upper shadow)
   if(candle.upperShadow > candle.body * 2.0 && 
      candle.lowerShadow < candle.body * 0.3 &&
      candle.upperShadow > candle.totalRange * 0.6) {
      
      double close = iClose(_Symbol, _Period, 1);
      if(close < mediumMA[1] || (UseFibonacci && currentFibo.isValid && 
         close <= currentFibo.level_382 && close >= currentFibo.level_236)) {
         isBearishPin = true;
      }
   }
   
   if(isBullishPin) return 1;
   if(isBearishPin) return -1;
   return 0;
}

//+------------------------------------------------------------------+
//| Detect Inside Bar Pattern                                         |
//+------------------------------------------------------------------+
bool DetectInsideBar()
{
   double high0 = iHigh(_Symbol, _Period, 1);
   double low0 = iLow(_Symbol, _Period, 1);
   double high1 = iHigh(_Symbol, _Period, 2);
   double low1 = iLow(_Symbol, _Period, 2);
   
   // Current bar is inside previous bar
   return (high0 < high1 && low0 > low1);
}

//+------------------------------------------------------------------+
//| Detect Structure Break (BOS/CHoCH)                                |
//+------------------------------------------------------------------+
int DetectStructureBreak()
{
   // Find recent swing high and low
   SwingPoint recentHigh = FindSwingHigh(5, 5);
   SwingPoint recentLow = FindSwingLow(5, 5);
   
   double close = iClose(_Symbol, _Period, 1);
   
   // Break of Structure Up (BOS)
   if(recentHigh.index > 0 && close > recentHigh.price) {
      return 1;
   }
   
   // Break of Structure Down
   if(recentLow.index > 0 && close < recentLow.price) {
      return -1;
   }
   
   return 0;
}

//+------------------------------------------------------------------+
//| Detect Liquidity Sweep                                            |
//+------------------------------------------------------------------+
int DetectLiquiditySweep()
{
   // Check for false breakout followed by reversal
   double high1 = iHigh(_Symbol, _Period, 1);
   double low1 = iLow(_Symbol, _Period, 1);
   double close1 = iClose(_Symbol, _Period, 1);
   double high2 = iHigh(_Symbol, _Period, 2);
   double low2 = iLow(_Symbol, _Period, 2);
   
   // Find recent swing levels
   SwingPoint swingHigh = FindSwingHigh(5, 5);
   SwingPoint swingLow = FindSwingLow(5, 5);
   
   // Bullish liquidity sweep: swept below low then closed above
   if(swingLow.index > 0 && low1 < swingLow.price && close1 > swingLow.price) {
      return 1;
   }
   
   // Bearish liquidity sweep: swept above high then closed below
   if(swingHigh.index > 0 && high1 > swingHigh.price && close1 < swingHigh.price) {
      return -1;
   }
   
   return 0;
}

//+------------------------------------------------------------------+
//| Find Swing High                                                   |
//+------------------------------------------------------------------+
SwingPoint FindSwingHigh(int lookback, int startFrom)
{
   SwingPoint swing;
   swing.price = 0;
   swing.time = 0;
   swing.index = -1;
   swing.isHigh = true;
   
   double highestHigh = 0;
   int highestIndex = -1;
   
   for(int i = startFrom; i < startFrom + lookback * 3 && i < Bars(_Symbol, _Period) - lookback; i++) {
      double high = iHigh(_Symbol, _Period, i);
      bool isSwingHigh = true;
      
      for(int j = 1; j <= lookback; j++) {
         if(i - j >= 0 && high <= iHigh(_Symbol, _Period, i - j)) isSwingHigh = false;
         if(i + j < Bars(_Symbol, _Period) && high <= iHigh(_Symbol, _Period, i + j)) isSwingHigh = false;
      }
      
      if(isSwingHigh && high > highestHigh) {
         highestHigh = high;
         highestIndex = i;
      }
   }
   
   if(highestIndex > 0) {
      swing.price = highestHigh;
      swing.time = iTime(_Symbol, _Period, highestIndex);
      swing.index = highestIndex;
   }
   
   return swing;
}

//+------------------------------------------------------------------+
//| Find Swing Low                                                    |
//+------------------------------------------------------------------+
SwingPoint FindSwingLow(int lookback, int startFrom)
{
   SwingPoint swing;
   swing.price = DBL_MAX;
   swing.time = 0;
   swing.index = -1;
   swing.isHigh = false;
   
   double lowestLow = DBL_MAX;
   int lowestIndex = -1;
   
   for(int i = startFrom; i < startFrom + lookback * 3 && i < Bars(_Symbol, _Period) - lookback; i++) {
      double low = iLow(_Symbol, _Period, i);
      bool isSwingLow = true;
      
      for(int j = 1; j <= lookback; j++) {
         if(i - j >= 0 && low >= iLow(_Symbol, _Period, i - j)) isSwingLow = false;
         if(i + j < Bars(_Symbol, _Period) && low >= iLow(_Symbol, _Period, i + j)) isSwingLow = false;
      }
      
      if(isSwingLow && low < lowestLow) {
         lowestLow = low;
         lowestIndex = i;
      }
   }
   
   if(lowestIndex > 0) {
      swing.price = lowestLow;
      swing.time = iTime(_Symbol, _Period, lowestIndex);
      swing.index = lowestIndex;
   }
   
   return swing;
}

//+------------------------------------------------------------------+
//| Update Advanced Fibonacci System                                  |
//+------------------------------------------------------------------+
void UpdateFibonacciSystem()
{
   SwingPoint swingHigh = FindSwingHigh(FiboSwingBars, FiboSwingBars);
   SwingPoint swingLow = FindSwingLow(FiboSwingBars, FiboSwingBars);
   
   if(swingHigh.index < 0 || swingLow.index < 0) return;
   
   // Check if we need to update Fibonacci
   bool needsUpdate = !currentFibo.isValid || 
                      currentFibo.high != swingHigh.price || 
                      currentFibo.low != swingLow.price;
   
   if(!needsUpdate) {
      // Check invalidation
      if(AutoInvalidateFibo && currentFibo.isValid) {
         double close = iClose(_Symbol, _Period, 1);
         if(currentFibo.isBullish && close < currentFibo.invalidationLevel) {
            currentFibo.isInvalidated = true;
            if(EnableDebugMode) Print("⚠️ Fibonacci invalidated (bearish break)");
         }
         else if(!currentFibo.isBullish && close > currentFibo.invalidationLevel) {
            currentFibo.isInvalidated = true;
            if(EnableDebugMode) Print("⚠️ Fibonacci invalidated (bullish break)");
         }
      }
      return;
   }
   
   // Determine direction
   bool isBullishSetup = swingLow.time > swingHigh.time;
   
   currentFibo.high = swingHigh.price;
   currentFibo.low = swingLow.price;
   currentFibo.timeHigh = swingHigh.time;
   currentFibo.timeLow = swingLow.time;
   currentFibo.isBullish = isBullishSetup;
   currentFibo.isValid = true;
   currentFibo.isInvalidated = false;
   
   // Calculate range
   double range = currentFibo.high - currentFibo.low;
   
   if(isBullishSetup) {
      // Bullish: Low to High
      currentFibo.level_0 = currentFibo.low;
      currentFibo.level_236 = currentFibo.low + range * 0.236;
      currentFibo.level_382 = currentFibo.low + range * 0.382;
      currentFibo.level_500 = currentFibo.low + range * 0.500;
      currentFibo.level_618 = currentFibo.low + range * 0.618;
      currentFibo.level_786 = currentFibo.low + range * 0.786;
      currentFibo.level_1000 = currentFibo.high;
      currentFibo.level_1272 = currentFibo.high + range * 0.272;
      currentFibo.level_1618 = currentFibo.high + range * 0.618;
      currentFibo.level_2618 = currentFibo.high + range * 1.618;
      currentFibo.invalidationLevel = currentFibo.low;
   }
   else {
      // Bearish: High to Low
      currentFibo.level_0 = currentFibo.high;
      currentFibo.level_236 = currentFibo.high - range * 0.236;
      currentFibo.level_382 = currentFibo.high - range * 0.382;
      currentFibo.level_500 = currentFibo.high - range * 0.500;
      currentFibo.level_618 = currentFibo.high - range * 0.618;
      currentFibo.level_786 = currentFibo.high - range * 0.786;
      currentFibo.level_1000 = currentFibo.low;
      currentFibo.level_1272 = currentFibo.low - range * 0.272;
      currentFibo.level_1618 = currentFibo.low - range * 0.618;
      currentFibo.level_2618 = currentFibo.low - range * 1.618;
      currentFibo.invalidationLevel = currentFibo.high;
   }
   
   // Multi-swing detection for confluence
   if(UseMultiSwing) {
      SwingPoint secondHigh = FindSwingHigh(FiboSwingBars, swingHigh.index + FiboSwingBars);
      SwingPoint secondLow = FindSwingLow(FiboSwingBars, swingLow.index + FiboSwingBars);
      
      if(secondHigh.index > 0 && secondLow.index > 0) {
         currentFibo.secondaryHigh = secondHigh.price;
         currentFibo.secondaryLow = secondLow.price;
         currentFibo.hasSecondary = true;
         
         // Find confluence zones (overlapping Fibonacci levels)
         if(UseFiboConfluence) {
            // Simplified confluence detection
            double secondRange = currentFibo.secondaryHigh - currentFibo.secondaryLow;
            double second618 = currentFibo.secondaryLow + secondRange * 0.618;
            double second382 = currentFibo.secondaryLow + secondRange * 0.382;
            
            currentFibo.confluenceZone1_Min = MathMin(currentFibo.level_618, second618) - range * 0.05;
            currentFibo.confluenceZone1_Max = MathMax(currentFibo.level_382, second382) + range * 0.05;
            currentFibo.hasConfluence = true;
         }
      }
   }
   
   // Draw Fibonacci
   if(DrawFibonacci && ShowFibonacciLevels) {
      DrawFibonacciOnChart();
   }
   
   if(EnableDebugMode) {
      Print("📐 Fibonacci updated: ", isBullishSetup ? "BULLISH" : "BEARISH", 
            " | Range: ", range / _Point, " pips");
   }
}

//+------------------------------------------------------------------+
//| Draw Fibonacci on Chart (Enhanced)                                |
//+------------------------------------------------------------------+
void DrawFibonacciOnChart()
{
   string objName = "Fibo_" + TimeToString(TimeCurrent(), TIME_DATE|TIME_MINUTES);
   
   // Delete old Fibonacci objects (keep last 5)
   CleanOldFibonacciObjects(5);
   
   if(ObjectCreate(0, objName, OBJ_FIBO, 0, currentFibo.timeLow, currentFibo.low, 
                   currentFibo.timeHigh, currentFibo.high)) {
      
      ObjectSetInteger(0, objName, OBJPROP_COLOR, clrGold);
      ObjectSetInteger(0, objName, OBJPROP_WIDTH, 2);
      ObjectSetInteger(0, objName, OBJPROP_BACK, true);
      ObjectSetInteger(0, objName, OBJPROP_RAY_RIGHT, true);
      
      // Set custom levels
      ObjectSetInteger(0, objName, OBJPROP_LEVELS, 11);
      ObjectSetDouble(0, objName, OBJPROP_LEVELVALUE, 0, 0.0);
      ObjectSetDouble(0, objName, OBJPROP_LEVELVALUE, 1, 0.236);
      ObjectSetDouble(0, objName, OBJPROP_LEVELVALUE, 2, 0.382);
      ObjectSetDouble(0, objName, OBJPROP_LEVELVALUE, 3, 0.5);
      ObjectSetDouble(0, objName, OBJPROP_LEVELVALUE, 4, 0.618);
      ObjectSetDouble(0, objName, OBJPROP_LEVELVALUE, 5, 0.786);
      ObjectSetDouble(0, objName, OBJPROP_LEVELVALUE, 6, 1.0);
      ObjectSetDouble(0, objName, OBJPROP_LEVELVALUE, 7, 1.272);
      ObjectSetDouble(0, objName, OBJPROP_LEVELVALUE, 8, 1.618);
      ObjectSetDouble(0, objName, OBJPROP_LEVELVALUE, 9, 2.0);
      ObjectSetDouble(0, objName, OBJPROP_LEVELVALUE, 10, 2.618);
   }
}

//+------------------------------------------------------------------+
//| Detect Bullish Engulfing                                          |
//+------------------------------------------------------------------+
bool DetectBullishEngulfing()
{
   double open1 = iOpen(_Symbol, _Period, 1);
   double close1 = iClose(_Symbol, _Period, 1);
   double open2 = iOpen(_Symbol, _Period, 2);
   double close2 = iClose(_Symbol, _Period, 2);
   
   bool prevBearish = close2 < open2;
   bool currBullish = close1 > open1;
   bool engulfs = close1 > open2 && open1 < close2;
   
   return (prevBearish && currBullish && engulfs);
}

//+------------------------------------------------------------------+
//| Detect Bearish Engulfing                                          |
//+------------------------------------------------------------------+
bool DetectBearishEngulfing()
{
   double open1 = iOpen(_Symbol, _Period, 1);
   double close1 = iClose(_Symbol, _Period, 1);
   double open2 = iOpen(_Symbol, _Period, 2);
   double close2 = iClose(_Symbol, _Period, 2);
   
   bool prevBullish = close2 > open2;
   bool currBearish = close1 < open1;
   bool engulfs = close1 < open2 && open1 > close2;
   
   return (prevBullish && currBearish && engulfs);
}

//+------------------------------------------------------------------+
//| Detect Hammer                                                     |
//+------------------------------------------------------------------+
bool DetectHammer()
{
   CandleInfo candle = GetCandleInfo(1);
   
   bool smallBody = candle.body < candle.totalRange * 0.3;
   bool longLowerShadow = candle.lowerShadow > candle.body * 2;
   bool smallUpperShadow = candle.upperShadow < candle.body * 0.5;
   
   return (smallBody && longLowerShadow && smallUpperShadow);
}

//+------------------------------------------------------------------+
//| Detect Shooting Star                                              |
//+------------------------------------------------------------------+
bool DetectShootingStar()
{
   CandleInfo candle = GetCandleInfo(1);
   
   bool smallBody = candle.body < candle.totalRange * 0.3;
   bool longUpperShadow = candle.upperShadow > candle.body * 2;
   bool smallLowerShadow = candle.lowerShadow < candle.body * 0.5;
   
   return (smallBody && longUpperShadow && smallLowerShadow);
}

//+------------------------------------------------------------------+
//| Open Buy Trade with Signal Score                                  |
//+------------------------------------------------------------------+
void OpenBuyTrade(SignalScore &signal)
{
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double atr = atrValues[0];
   
   // Calculate Stop Loss
   double slDistance = atr * ATR_Multiplier_SL;
   double sl = ask - slDistance;
   
   // Fibonacci SL override
   if(UseFibonacci && currentFibo.isValid && currentFibo.isBullish) {
      sl = MathMax(sl, currentFibo.level_0 - atr * 0.5);
   }
   
   // Calculate Take Profit targets
   double tp1 = 0, tp2 = 0, tp3 = 0;
   
   if(UseMultiTargetTP && UseFibonacci && currentFibo.isValid) {
      tp1 = currentFibo.level_1272;
      tp2 = currentFibo.level_1618;
      tp3 = currentFibo.level_2618;
   }
   else {
      double tpDistance = slDistance * RiskRewardRatio;
      tp1 = ask + tpDistance;
      tp2 = ask + tpDistance * 1.5;
      tp3 = ask + tpDistance * 2.0;
   }
   
   // Use primary TP
   double tp = tp1;
   
   // Normalize
   sl = NormalizeDouble(sl, _Digits);
   tp = NormalizeDouble(tp, _Digits);
   
   // Calculate lot size
   double lots = CalculateLotSize(slDistance);
   
   // Open trade
   if(trade.Buy(lots, _Symbol, ask, sl, tp, TradeComment)) {
      Print("✅ BUY opened | Score: ", signal.totalScore, " | Lots: ", lots, 
            " | Price: ", ask, " | SL: ", sl, " | TP: ", tp);
      LogTrade("OPEN", "BUY", lots, ask, sl, tp, signal.totalScore, signal.reason, 0);
      
      // Draw entry marker
      if(ShowEntryMarkers) {
         DrawEntryMarker(TimeCurrent(), ask, "BUY", signal.totalScore);
      }
   }
   else {
      Print("❌ Error opening BUY: ", trade.ResultRetcodeDescription());
   }
}

//+------------------------------------------------------------------+
//| Open Sell Trade with Signal Score                                 |
//+------------------------------------------------------------------+
void OpenSellTrade(SignalScore &signal)
{
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double atr = atrValues[0];
   
   // Calculate Stop Loss
   double slDistance = atr * ATR_Multiplier_SL;
   double sl = bid + slDistance;
   
   // Fibonacci SL override
   if(UseFibonacci && currentFibo.isValid && !currentFibo.isBullish) {
      sl = MathMin(sl, currentFibo.level_0 + atr * 0.5);
   }
   
   // Calculate Take Profit targets
   double tp1 = 0, tp2 = 0, tp3 = 0;
   
   if(UseMultiTargetTP && UseFibonacci && currentFibo.isValid) {
      tp1 = currentFibo.level_1272;
      tp2 = currentFibo.level_1618;
      tp3 = currentFibo.level_2618;
   }
   else {
      double tpDistance = slDistance * RiskRewardRatio;
      tp1 = bid - tpDistance;
      tp2 = bid - tpDistance * 1.5;
      tp3 = bid - tpDistance * 2.0;
   }
   
   double tp = tp1;
   
   sl = NormalizeDouble(sl, _Digits);
   tp = NormalizeDouble(tp, _Digits);
   
   double lots = CalculateLotSize(slDistance);
   
   if(trade.Sell(lots, _Symbol, bid, sl, tp, TradeComment)) {
      Print("✅ SELL opened | Score: ", signal.totalScore, " | Lots: ", lots, 
            " | Price: ", bid, " | SL: ", sl, " | TP: ", tp);
      LogTrade("OPEN", "SELL", lots, bid, sl, tp, signal.totalScore, signal.reason, 0);
      
      if(ShowEntryMarkers) {
         DrawEntryMarker(TimeCurrent(), bid, "SELL", signal.totalScore);
      }
   }
   else {
      Print("❌ Error opening SELL: ", trade.ResultRetcodeDescription());
   }
}

//+------------------------------------------------------------------+
//| Calculate Lot Size                                                |
//+------------------------------------------------------------------+
double CalculateLotSize(double slDistance)
{
   double accountSize = UseEquityForRisk ? 
                        AccountInfoDouble(ACCOUNT_EQUITY) : 
                        AccountInfoDouble(ACCOUNT_BALANCE);
   
   double riskAmount = accountSize * (RiskPercent / 100.0);
   
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   
   double slInTicks = slDistance / tickSize;
   double lots = riskAmount / (slInTicks * tickValue);
   
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   lots = MathFloor(lots / lotStep) * lotStep;
   
   lots = MathMax(lots, MinLotSize);
   lots = MathMin(lots, MaxLotSize);
   
   return lots;
}

//+------------------------------------------------------------------+
//| Manage All Open Positions (Advanced)                              |
//+------------------------------------------------------------------+
void ManageAllPositions()
{
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong ticket = PositionGetTicket(i);
      if(ticket <= 0) continue;
      
      if(PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      if(PositionGetInteger(POSITION_MAGIC) != MagicNumber) continue;
      
      ManageSinglePosition(ticket);
   }
}

//+------------------------------------------------------------------+
//| Manage Single Position (Multi-Stage)                              |
//+------------------------------------------------------------------+
void ManageSinglePosition(ulong ticket)
{
   double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
   double currentSL = PositionGetDouble(POSITION_SL);
   double currentTP = PositionGetDouble(POSITION_TP);
   ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
   datetime openTime = (datetime)PositionGetInteger(POSITION_TIME);
   
   double currentPrice = (posType == POSITION_TYPE_BUY) ? 
                         SymbolInfoDouble(_Symbol, SYMBOL_BID) : 
                         SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   
   double profitPips = 0;
   if(posType == POSITION_TYPE_BUY) {
      profitPips = (currentPrice - openPrice) / _Point;
   } else {
      profitPips = (openPrice - currentPrice) / _Point;
   }
   
   // Multi-stage breakeven
   if(UseMultiStageBreakeven) {
      ManageMultiStageBreakeven(ticket, posType, openPrice, currentSL, currentTP, profitPips);
   }
   
   // Smart trailing stop
   if(UseSmartTrailing && profitPips >= TrailingStart) {
      ManageSmartTrailing(ticket, posType, openPrice, currentSL, currentTP, currentPrice, profitPips);
   }
   
   // Partial TP (scale out)
   if(UsePartialTP) {
      ManagePartialTP(ticket, posType, profitPips);
   }
   
   // Time-based exit
   if(UseTimeBasedExit) {
      int hoursOpen = (int)((TimeCurrent() - openTime) / 3600);
      if(hoursOpen >= MaxTradeHours) {
         if(trade.PositionClose(ticket)) {
            Print("⏰ Position closed by time exit. Ticket: ", ticket);
         }
      }
   }
   
   // Volatility spike exit
   if(UseVolatilitySpikeExit) {
      double atr = atrValues[0];
      double avgATR = 0;
      for(int i = 0; i < 20; i++) avgATR += atrValues[i];
      avgATR /= 20.0;
      
      if(atr > avgATR * VolatilitySpikeMultiplier) {
         if(trade.PositionClose(ticket)) {
            Print("⚡ Position closed by volatility spike. Ticket: ", ticket);
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Multi-Stage Breakeven Management                                  |
//+------------------------------------------------------------------+
void ManageMultiStageBreakeven(ulong ticket, ENUM_POSITION_TYPE posType, 
                               double openPrice, double currentSL, double currentTP, 
                               double profitPips)
{
   bool needsUpdate = false;
   double newSL = currentSL;
   
   // Stage 1
   if(profitPips >= Breakeven1_Pips) {
      if(posType == POSITION_TYPE_BUY && currentSL < openPrice) {
         newSL = openPrice + Breakeven1_Offset * _Point;
         needsUpdate = true;
      }
      else if(posType == POSITION_TYPE_SELL && currentSL > openPrice) {
         newSL = openPrice - Breakeven1_Offset * _Point;
         needsUpdate = true;
      }
   }
   
   // Stage 2
   if(profitPips >= Breakeven2_Pips) {
      double stage2Level = (posType == POSITION_TYPE_BUY) ? 
                           openPrice + Breakeven2_Offset * _Point :
                           openPrice - Breakeven2_Offset * _Point;
      
      if(posType == POSITION_TYPE_BUY && stage2Level > currentSL) {
         newSL = stage2Level;
         needsUpdate = true;
      }
      else if(posType == POSITION_TYPE_SELL && stage2Level < currentSL) {
         newSL = stage2Level;
         needsUpdate = true;
      }
   }
   
   if(needsUpdate) {
      newSL = NormalizeDouble(newSL, _Digits);
      if(trade.PositionModify(ticket, newSL, currentTP)) {
         Print("🎯 Breakeven updated. Ticket: ", ticket, " | New SL: ", newSL);
      }
   }
}

//+------------------------------------------------------------------+
//| Smart Trailing Stop Management                                    |
//+------------------------------------------------------------------+
void ManageSmartTrailing(ulong ticket, ENUM_POSITION_TYPE posType, 
                        double openPrice, double currentSL, double currentTP, 
                        double currentPrice, double profitPips)
{
   double newSL = currentSL;
   bool needsUpdate = false;
   
   if(TrailingMode == TRAILING_ATR) {
      double atr = atrValues[0];
      double trailDistance = atr * 1.5;
      
      if(posType == POSITION_TYPE_BUY) {
         newSL = currentPrice - trailDistance;
         if(newSL > currentSL && newSL > openPrice) {
            needsUpdate = true;
         }
      }
      else {
         newSL = currentPrice + trailDistance;
         if(newSL < currentSL && newSL < openPrice) {
            needsUpdate = true;
         }
      }
   }
   else if(TrailingMode == TRAILING_STRUCTURE) {
      // Trail based on swing levels
      SwingPoint recentSwing = (posType == POSITION_TYPE_BUY) ? 
                                FindSwingLow(5, 5) : FindSwingHigh(5, 5);
      
      if(recentSwing.index > 0) {
         double buffer = atrValues[0] * 0.5;
         if(posType == POSITION_TYPE_BUY) {
            newSL = recentSwing.price - buffer;
            if(newSL > currentSL && newSL > openPrice) needsUpdate = true;
         }
         else {
            newSL = recentSwing.price + buffer;
            if(newSL < currentSL && newSL < openPrice) needsUpdate = true;
         }
      }
   }
   else if(TrailingMode == TRAILING_FIBONACCI) {
      // Trail based on Fibonacci levels
      if(UseFibonacci && currentFibo.isValid) {
         if(posType == POSITION_TYPE_BUY && currentFibo.isBullish) {
            newSL = currentFibo.level_382;
            if(newSL > currentSL && newSL > openPrice) needsUpdate = true;
         }
         else if(posType == POSITION_TYPE_SELL && !currentFibo.isBullish) {
            newSL = currentFibo.level_382;
            if(newSL < currentSL && newSL < openPrice) needsUpdate = true;
         }
      }
   }
   
   if(needsUpdate) {
      newSL = NormalizeDouble(newSL, _Digits);
      if(trade.PositionModify(ticket, newSL, currentTP)) {
         Print("📈 Trailing stop updated. Ticket: ", ticket, " | New SL: ", newSL);
      }
   }
}

//+------------------------------------------------------------------+
//| Manage Partial TP (Scale Out)                                     |
//+------------------------------------------------------------------+
void ManagePartialTP(ulong ticket, ENUM_POSITION_TYPE posType, double profitPips)
{
   // This is simplified - in full implementation, would track per-position state
   // For now, just demonstrates the concept
   
   double volume = PositionGetDouble(POSITION_VOLUME);
   
   // TP1: Close 50% at TP1 level
   if(profitPips >= TrailingStart && volume > MinLotSize * 1.5) {
      double closeVolume = NormalizeDouble(volume * (TP1_ClosePercent / 100.0), 2);
      // Partial close would go here (requires position modification)
      // trade.PositionClosePartial(ticket, closeVolume);
   }
}

//+------------------------------------------------------------------+
//| Count Open Positions                                              |
//+------------------------------------------------------------------+
int CountOpenPositions()
{
   int count = 0;
   for(int i = 0; i < PositionsTotal(); i++) {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0 && PositionGetInteger(POSITION_MAGIC) == MagicNumber) {
         count++;
      }
   }
   return count;
}

//+------------------------------------------------------------------+
//| Count Positions for Specific Symbol                               |
//+------------------------------------------------------------------+
int CountPositionsForSymbol(string symbol)
{
   int count = 0;
   for(int i = 0; i < PositionsTotal(); i++) {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0 && 
         PositionGetString(POSITION_SYMBOL) == symbol && 
         PositionGetInteger(POSITION_MAGIC) == MagicNumber) {
         count++;
      }
   }
   return count;
}

//+------------------------------------------------------------------+
//| Safety Checks                                                     |
//+------------------------------------------------------------------+
bool PassSafetyChecks()
{
   // Minimum equity
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   if(equity < MinEquity) {
      if(EnableDebugMode) Print("⚠️ Equity below minimum");
      return false;
   }
   
   // Daily loss limit
   double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   double dailyLoss = dailyStartBalance - currentBalance;
   double maxLoss = dailyStartBalance * (MaxDailyLossPercent / 100.0);
   
   if(dailyLoss >= maxLoss) {
      Print("🛑 Daily loss limit reached!");
      return false;
   }
   
   // Drawdown protection
   if(equity < peakEquity) {
      double drawdown = (peakEquity - equity) / peakEquity * 100.0;
      if(drawdown >= MaxDrawdownPercent) {
         Print("🛑 Max drawdown reached: ", drawdown, "%");
         return false;
      }
   }
   else {
      peakEquity = equity;
   }
   
   // Spread filter
   double spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD) * _Point;
   double spreadPips = spread / _Point / 10.0;
   
   if(spreadPips > MaxSpreadPips) {
      if(EnableDebugMode) Print("⚠️ Spread too high: ", spreadPips, " pips");
      return false;
   }
   
   // Time filter
   if(UseTimeFilter) {
      MqlDateTime dt;
      TimeToStruct(TimeCurrent(), dt);
      
      if(dt.hour < StartHour || dt.hour >= EndHour) return false;
      
      switch(dt.day_of_week) {
         case 1: if(!TradeMon) return false; break;
         case 2: if(!TradeTue) return false; break;
         case 3: if(!TradeWed) return false; break;
         case 4: if(!TradeThu) return false; break;
         case 5: if(!TradeFri) return false; break;
         default: return false;
      }
   }
   
   // News safe mode
   if(NewsSafeMode) {
      // Placeholder for news filter logic
      // Would integrate with economic calendar API
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Check Daily Reset                                                 |
//+------------------------------------------------------------------+
void CheckDailyReset()
{
   MqlDateTime currentTime, lastTime;
   TimeToStruct(TimeCurrent(), currentTime);
   TimeToStruct(lastTradeDate, lastTime);
   
   if(currentTime.day != lastTime.day || currentTime.mon != lastTime.mon || 
      currentTime.year != lastTime.year) {
      dailyStartBalance = AccountInfoDouble(ACCOUNT_BALANCE);
      todayTradeCount = 0;
      lastTradeDate = TimeCurrent();
      Print("📅 Daily reset | Starting balance: ", dailyStartBalance);
   }
}

//+------------------------------------------------------------------+
//| Enhanced Trade Logging                                            |
//+------------------------------------------------------------------+
void LogTrade(string action, string type, double lots, double price, double sl, double tp,
              double signalScore, string reason, double profit)
{
   if(!EnableEnhancedLogging || logFileHandle == INVALID_HANDLE) return;
   
   string timestamp = TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS);
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   string regime = EnumToString(currentRegime);
   
   FileWrite(logFileHandle, timestamp, action, _Symbol, type, lots, price, sl, tp,
             DoubleToString(signalScore, 1), regime, reason, profit, balance, TradeComment);
   FileFlush(logFileHandle);
}

//+------------------------------------------------------------------+
//| Create Enhanced Dashboard                                         |
//+------------------------------------------------------------------+
void CreateEnhancedDashboard()
{
   int xPos = 20;
   int yPos = 30;
   int lineHeight = 18;
   int col2Offset = 180;
   
   // Title
   CreateLabel(dashboardObjectPrefix + "Title", xPos, yPos, "SunskyxAI v2.3", clrWhite, 11, "Arial Bold");
   yPos += lineHeight + 5;
   
   // Symbol
   CreateLabel(dashboardObjectPrefix + "Symbol", xPos, yPos, "Symbol: " + _Symbol, clrWhite, 9, "Arial Bold");
   yPos += lineHeight + 3;
   
   // Separator
   CreateRectangle(dashboardObjectPrefix + "Sep1", xPos, yPos, 350, 1, clrGray);
   yPos += 8;
   
   // Market Status Section
   CreateLabel(dashboardObjectPrefix + "RegimeLabel", xPos, yPos, "Market Regime:", DashboardColor, 8);
   CreateLabel(dashboardObjectPrefix + "Regime", xPos + col2Offset, yPos, "---", clrYellow, 8);
   yPos += lineHeight;
   
   CreateLabel(dashboardObjectPrefix + "BiasLabel", xPos, yPos, "Directional Bias:", DashboardColor, 8);
   CreateLabel(dashboardObjectPrefix + "Bias", xPos + col2Offset, yPos, "0", clrYellow, 8);
   yPos += lineHeight;
   
   CreateLabel(dashboardObjectPrefix + "ADXLabel", xPos, yPos, "ADX Strength:", DashboardColor, 8);
   CreateLabel(dashboardObjectPrefix + "ADX", xPos + col2Offset, yPos, "0.0", clrYellow, 8);
   yPos += lineHeight + 3;
   
   // Separator
   CreateRectangle(dashboardObjectPrefix + "Sep2", xPos, yPos, 350, 1, clrGray);
   yPos += 8;
   
   if(ShowDetailedScores) {
      // Signal Scores Section
      CreateLabel(dashboardObjectPrefix + "ScoresTitle", xPos, yPos, "=== SIGNAL BREAKDOWN ===", clrWhite, 8, "Arial Bold");
      yPos += lineHeight;
      
      CreateLabel(dashboardObjectPrefix + "TrendLabel", xPos, yPos, "Trend:", DashboardColor, 8);
      CreateLabel(dashboardObjectPrefix + "Trend", xPos + col2Offset, yPos, "0.0", clrYellow, 8);
      yPos += lineHeight;
      
      CreateLabel(dashboardObjectPrefix + "FiboLabel", xPos, yPos, "Fibonacci:", DashboardColor, 8);
      CreateLabel(dashboardObjectPrefix + "Fibo", xPos + col2Offset, yPos, "0.0", clrYellow, 8);
      yPos += lineHeight;
      
      CreateLabel(dashboardObjectPrefix + "PALabel", xPos, yPos, "Price Action:", DashboardColor, 8);
      CreateLabel(dashboardObjectPrefix + "PA", xPos + col2Offset, yPos, "0.0", clrYellow, 8);
      yPos += lineHeight;
      
      CreateLabel(dashboardObjectPrefix + "MomentumLabel", xPos, yPos, "Momentum:", DashboardColor, 8);
      CreateLabel(dashboardObjectPrefix + "Momentum", xPos + col2Offset, yPos, "0.0", clrYellow, 8);
      yPos += lineHeight;
      
      CreateLabel(dashboardObjectPrefix + "DivLabel", xPos, yPos, "Divergence:", DashboardColor, 8);
      CreateLabel(dashboardObjectPrefix + "Div", xPos + col2Offset, yPos, "0.0", clrYellow, 8);
      yPos += lineHeight;
      
      CreateLabel(dashboardObjectPrefix + "VolLabel", xPos, yPos, "Volatility:", DashboardColor, 8);
      CreateLabel(dashboardObjectPrefix + "Vol", xPos + col2Offset, yPos, "0.0", clrYellow, 8);
      yPos += lineHeight;
      
      CreateLabel(dashboardObjectPrefix + "QualLabel", xPos, yPos, "Quality:", DashboardColor, 8);
      CreateLabel(dashboardObjectPrefix + "Qual", xPos + col2Offset, yPos, "0.0", clrYellow, 8);
      yPos += lineHeight + 3;
      
      // Separator
      CreateRectangle(dashboardObjectPrefix + "Sep3", xPos, yPos, 350, 1, clrGray);
      yPos += 8;
   }
   
   // Total Signal Score (Large)
   CreateLabel(dashboardObjectPrefix + "TotalLabel", xPos, yPos, "TOTAL SCORE:", clrWhite, 9, "Arial Bold");
   CreateLabel(dashboardObjectPrefix + "Total", xPos + col2Offset, yPos, "0.0", clrLime, 10, "Arial Bold");
   yPos += lineHeight;
   
   if(ShowTradeReadiness) {
      // Trade Readiness Percentage
      CreateLabel(dashboardObjectPrefix + "ReadinessLabel", xPos, yPos, "Trade Readiness:", clrWhite, 8);
      CreateLabel(dashboardObjectPrefix + "Readiness", xPos + col2Offset, yPos, "0%", clrYellow, 8);
      yPos += lineHeight;
      
      // Progress Bar
      CreateRectangle(dashboardObjectPrefix + "ProgressBG", xPos, yPos, 330, 12, clrDarkSlateGray);
      CreateRectangle(dashboardObjectPrefix + "ProgressBar", xPos + 2, yPos + 2, 1, 8, clrLime);
      yPos += 18;
   }
   
   // Separator
   CreateRectangle(dashboardObjectPrefix + "Sep4", xPos, yPos, 350, 1, clrGray);
   yPos += 8;
   
   // Positions Section
   CreateLabel(dashboardObjectPrefix + "PosLabel", xPos, yPos, "Open Positions:", DashboardColor, 8);
   CreateLabel(dashboardObjectPrefix + "Positions", xPos + col2Offset, yPos, "0/3", clrYellow, 8);
   yPos += lineHeight;
   
   CreateLabel(dashboardObjectPrefix + "BalLabel", xPos, yPos, "Balance:", DashboardColor, 8);
   CreateLabel(dashboardObjectPrefix + "Balance", xPos + col2Offset, yPos, "0.00", clrYellow, 8);
   yPos += lineHeight;
   
   CreateLabel(dashboardObjectPrefix + "EquityLabel", xPos, yPos, "Equity:", DashboardColor, 8);
   CreateLabel(dashboardObjectPrefix + "Equity", xPos + col2Offset, yPos, "0.00", clrYellow, 8);
   yPos += lineHeight + 3;
   
   // Status Indicator
   CreateLabel(dashboardObjectPrefix + "Status", xPos, yPos, "● MONITORING", clrLime, 8, "Arial Bold");
}

//+------------------------------------------------------------------+
//| Update Dashboard                                                  |
//+------------------------------------------------------------------+
void UpdateDashboard()
{
   if(!ShowDashboard) return;
   
   string regimeText = "Regime: " + EnumToString(currentRegime);
   string biasText = StringFormat("Bias: %.0f", directionalBias);
   string scoreText = StringFormat("Score: %.0f", 0.0); // Would show last signal score
   string posText = StringFormat("Positions: %d/%d", CountOpenPositions(), MaxOpenTrades);
   
   ObjectSetString(0, dashboardObjectPrefix + "Regime", OBJPROP_TEXT, regimeText);
   ObjectSetString(0, dashboardObjectPrefix + "Bias", OBJPROP_TEXT, biasText);
   ObjectSetString(0, dashboardObjectPrefix + "Score", OBJPROP_TEXT, scoreText);
   ObjectSetString(0, dashboardObjectPrefix + "Positions", OBJPROP_TEXT, posText);
}

//+------------------------------------------------------------------+
//| Create Label Helper                                               |
//+------------------------------------------------------------------+
void CreateLabel(string name, int x, int y, string text, color clr, int fontSize, string font="Arial")
{
   if(ObjectFind(0, name) < 0) {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, fontSize);
   ObjectSetString(0, name, OBJPROP_FONT, font);
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
}

//+------------------------------------------------------------------+
//| Draw Entry Marker                                                 |
//+------------------------------------------------------------------+
void DrawEntryMarker(datetime time, double price, string type, double score)
{
   string objName = "Entry_" + TimeToString(time, TIME_DATE|TIME_MINUTES);
   color arrowColor = (type == "BUY") ? clrLime : clrRed;
   int arrowCode = (type == "BUY") ? 233 : 234;
   
   if(ObjectCreate(0, objName, OBJ_ARROW, 0, time, price)) {
      ObjectSetInteger(0, objName, OBJPROP_COLOR, arrowColor);
      ObjectSetInteger(0, objName, OBJPROP_ARROWCODE, arrowCode);
      ObjectSetInteger(0, objName, OBJPROP_WIDTH, 3);
      ObjectSetString(0, objName, OBJPROP_TEXT, StringFormat("%s (%.0f)", type, score));
   }
}

//+------------------------------------------------------------------+
//| Clean Old Fibonacci Objects                                       |
//+------------------------------------------------------------------+
void CleanOldFibonacciObjects(int keepLast)
{
   int count = 0;
   
   for(int i = ObjectsTotal(0) - 1; i >= 0; i--) {
      string name = ObjectName(0, i);
      if(StringFind(name, "Fibo_") >= 0) {
         count++;
         if(count > keepLast) {
            ObjectDelete(0, name);
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Delete All Chart Objects                                          |
//+------------------------------------------------------------------+
void DeleteAllChartObjects()
{
   for(int i = ObjectsTotal(0) - 1; i >= 0; i--) {
      string name = ObjectName(0, i);
      if(StringFind(name, dashboardObjectPrefix) >= 0 || 
         StringFind(name, "Fibo_") >= 0 ||
         StringFind(name, "Entry_") >= 0) {
         ObjectDelete(0, name);
      }
   }
}

//+------------------------------------------------------------------+
//| Initialize Status CSV                                             |
//+------------------------------------------------------------------+
void InitializeStatusCSV()
{
   string csvFileName = "SunskyxAI_v2_Status_" + _Symbol + "_" + TimeToString(TimeCurrent(), TIME_DATE) + ".csv";
   statusFileHandle = FileOpen(csvFileName, FILE_WRITE|FILE_CSV|FILE_COMMON, ",");
   if(statusFileHandle != INVALID_HANDLE) {
      FileWrite(statusFileHandle, "Timestamp", "Symbol", "Regime", "DirectionalBias", "SignalScore", 
               "TrendScore", "FibonacciScore", "PriceActionScore", "MomentumScore", 
               "DivergenceScore", "VolatilityScore", "QualityScore", "OpenPositions", "Balance", "Equity");
   }
}

//+------------------------------------------------------------------+
//| Initialize HTML Report                                            |
//+------------------------------------------------------------------+
void InitializeHTMLReport()
{
   string htmlFileName = "SunskyxAI_v2_Report_" + _Symbol + ".html";
   htmlReportHandle = FileOpen(htmlFileName, FILE_WRITE|FILE_TXT|FILE_COMMON);
   if(htmlReportHandle != INVALID_HANDLE) {
      FileWrite(htmlReportHandle, "<!DOCTYPE html>");
      FileWrite(htmlReportHandle, "<html><head><title>SunskyxAI FiboPro v2 - Trading Report</title>");
      FileWrite(htmlReportHandle, "<style>body{font-family:Arial;margin:20px;} table{border-collapse:collapse;width:100%;} th,td{border:1px solid #ddd;padding:8px;text-align:left;} th{background-color:#f2f2f2;}</style>");
      FileWrite(htmlReportHandle, "</head><body>");
      FileWrite(htmlReportHandle, "<h1>SunskyxAI FiboPro v2 - Trading Report</h1>");
      FileWrite(htmlReportHandle, "<h2>Symbol: " + _Symbol + "</h2>");
      FileWrite(htmlReportHandle, "<div id='status'></div>");
      FileWrite(htmlReportHandle, "<table id='signals'><tr><th>Time</th><th>Regime</th><th>Signal Score</th><th>Trend</th><th>Fibonacci</th><th>Price Action</th><th>Momentum</th><th>Positions</th></tr>");
   }
}

//+------------------------------------------------------------------+
//| Update Reports                                                    |
//+------------------------------------------------------------------+
void UpdateReports(SignalScore &signal)
{
   string timestamp = TimeToString(TimeCurrent(), TIME_DATE|TIME_MINUTES);
   
   // Update Status CSV
   if(GenerateStatusCSV && statusFileHandle != INVALID_HANDLE) {
      FileWrite(statusFileHandle, timestamp, _Symbol, EnumToString(currentRegime), directionalBias, 
               signal.totalScore, signal.trendScore, signal.fibonacciScore, signal.priceActionScore,
               signal.momentumScore, signal.divergenceScore, signal.volatilityScore, signal.qualityScore,
               CountOpenPositions(), AccountInfoDouble(ACCOUNT_BALANCE), AccountInfoDouble(ACCOUNT_EQUITY));
      FileFlush(statusFileHandle);
   }
   
   // Update HTML Report
   if(GenerateHTMLReport && htmlReportHandle != INVALID_HANDLE) {
      // Rewrite the status section
      FileSeek(htmlReportHandle, 0, SEEK_END);
      FileWrite(htmlReportHandle, "<tr><td>" + timestamp + "</td><td>" + EnumToString(currentRegime) + "</td><td>" + 
               DoubleToString(signal.totalScore, 1) + "</td><td>" + DoubleToString(signal.trendScore, 1) + "</td><td>" +
               DoubleToString(signal.fibonacciScore, 1) + "</td><td>" + DoubleToString(signal.priceActionScore, 1) + "</td><td>" +
               DoubleToString(signal.momentumScore, 1) + "</td><td>" + IntegerToString(CountOpenPositions()) + "</td></tr>");
      FileFlush(htmlReportHandle);
   }
}
//+------------------------------------------------------------------+
