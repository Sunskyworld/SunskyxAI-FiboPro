//+------------------------------------------------------------------+
//|                                        SunskyxAI_FiboPro.mq5     |
//|                        Intelligent Multi-Asset Trading Bot       |
//|                                 Professional MT5 Expert Advisor  |
//+------------------------------------------------------------------+
#property copyright "Sunskyx AI"
#property link      "https://sunskyx.ai"
#property version   "1.00"
#property strict

#include <Trade\Trade.mqh>

//+------------------------------------------------------------------+
//| Input Parameters - Risk & Money Management                        |
//+------------------------------------------------------------------+
input group "===== RISK & MONEY MANAGEMENT ====="
input double   RiskPercent = 2.0;                    // Risk per trade (% of balance)
input bool     UseEquityForRisk = false;             // Use Equity instead of Balance
input double   MinLotSize = 0.01;                    // Minimum lot size
input double   MaxLotSize = 10.0;                    // Maximum lot size
input double   RiskRewardRatio = 2.0;                // Minimum Risk:Reward ratio

//+------------------------------------------------------------------+
//| Input Parameters - Indicators                                     |
//+------------------------------------------------------------------+
input group "===== TREND INDICATORS ====="
input int      FastMA_Period = 20;                   // Fast MA Period
input int      SlowMA_Period = 50;                   // Slow MA Period
input int      LongTermMA_Period = 200;              // Long-term Trend Filter MA
input ENUM_MA_METHOD MA_Method = MODE_EMA;           // MA Method
input ENUM_APPLIED_PRICE MA_Price = PRICE_CLOSE;    // MA Applied Price
input bool     UseHigherTFConfirmation = false;      // Use Higher Timeframe Confirmation
input ENUM_TIMEFRAMES HigherTF = PERIOD_H4;         // Higher Timeframe

input group "===== MOMENTUM INDICATORS ====="
input int      RSI_Period = 14;                      // RSI Period
input double   RSI_Oversold = 30.0;                  // RSI Oversold Level
input double   RSI_Overbought = 70.0;                // RSI Overbought Level
input int      MACD_Fast = 12;                       // MACD Fast EMA
input int      MACD_Slow = 26;                       // MACD Slow EMA
input int      MACD_Signal = 9;                      // MACD Signal Period
input int      Stoch_K = 5;                          // Stochastic %K Period
input int      Stoch_D = 3;                          // Stochastic %D Period
input int      Stoch_Slowing = 3;                    // Stochastic Slowing
input double   Stoch_Oversold = 20.0;                // Stochastic Oversold
input double   Stoch_Overbought = 80.0;              // Stochastic Overbought

input group "===== VOLATILITY ====="
input int      ATR_Period = 14;                      // ATR Period
input double   ATR_Multiplier_SL = 2.0;              // ATR Multiplier for Stop Loss
input double   MinATR_Filter = 0.0;                  // Minimum ATR (0 = disabled)

//+------------------------------------------------------------------+
//| Input Parameters - Fibonacci                                      |
//+------------------------------------------------------------------+
input group "===== FIBONACCI SETTINGS ====="
input bool     UseFibonacci = true;                  // Enable Fibonacci Analysis
input int      FiboSwingBars = 10;                   // Bars for swing detection
input double   FiboEntryMin = 38.2;                  // Min Fibonacci entry level (%)
input double   FiboEntryMax = 61.8;                  // Max Fibonacci entry level (%)
input bool     UseFiboSL = true;                     // Use Fibonacci-based Stop Loss
input bool     UseFiboTP = true;                     // Use Fibonacci Extension TP
input double   FiboTPLevel = 161.8;                  // Fibonacci TP Extension (%)
input bool     DrawFibonacci = true;                 // Draw Fibonacci on chart

//+------------------------------------------------------------------+
//| Input Parameters - Price Action                                   |
//+------------------------------------------------------------------+
input group "===== PRICE ACTION ====="
input bool     UseBreakout = true;                   // Enable Breakout Detection
input int      BreakoutBars = 20;                    // Bars for breakout detection
input bool     UseCandlePatterns = true;             // Enable Candle Pattern Detection
input double   MinCandleRange = 0.0;                 // Min candle range (pips, 0=auto)
input bool     RequireStrongMomentum = true;         // Require momentum confirmation

//+------------------------------------------------------------------+
//| Input Parameters - Divergence                                     |
//+------------------------------------------------------------------+
input group "===== DIVERGENCE DETECTION ====="
input bool     UseDivergence = true;                 // Enable RSI Divergence
input int      DivergenceLookback = 50;              // Bars to look back for divergence

//+------------------------------------------------------------------+
//| Input Parameters - Trade Management                               |
//+------------------------------------------------------------------+
input group "===== TRADE MANAGEMENT ====="
input bool     UseBreakeven = true;                  // Enable Breakeven
input double   BreakevenPips = 20.0;                 // Pips profit to move to breakeven
input double   BreakevenOffset = 5.0;                // Pips offset for breakeven
input bool     UseTrailing = true;                   // Enable Trailing Stop
input double   TrailingStart = 30.0;                 // Pips profit to start trailing
input double   TrailingStop = 20.0;                  // Trailing stop distance (pips)
input double   TrailingStep = 10.0;                  // Trailing step (pips)
input bool     UseParabolicExit = false;             // Use Parabolic SAR for exit
input double   SAR_Step = 0.02;                      // Parabolic SAR Step
input double   SAR_Maximum = 0.2;                    // Parabolic SAR Maximum

//+------------------------------------------------------------------+
//| Input Parameters - Safety & Filters                               |
//+------------------------------------------------------------------+
input group "===== SAFETY & FILTERS ====="
input int      MaxOpenTrades = 3;                    // Maximum open positions
input double   MaxDailyLoss = 5.0;                   // Max daily loss (% of balance)
input double   MinEquity = 100.0;                    // Minimum equity to trade
input double   MaxSpreadPips = 3.0;                  // Maximum spread (pips)
input bool     UseTimeFilter = false;                // Enable time filter
input int      StartHour = 0;                        // Start trading hour
input int      EndHour = 23;                         // End trading hour
input bool     TradeMon = true;                      // Trade on Monday
input bool     TradeTue = true;                      // Trade on Tuesday
input bool     TradWed = true;                       // Trade on Wednesday
input bool     TradeThu = true;                      // Trade on Thursday
input bool     TradeFri = true;                      // Trade on Friday

//+------------------------------------------------------------------+
//| Input Parameters - General                                        |
//+------------------------------------------------------------------+
input group "===== GENERAL SETTINGS ====="
input int      MagicNumber = 777888;                 // Magic Number
input string   TradeComment = "SunskyxAI_FiboPro";   // Trade Comment
input int      Slippage = 10;                        // Max Slippage (points)
input bool     EnableLogging = true;                 // Enable CSV Logging

//+------------------------------------------------------------------+
//| Global Variables                                                  |
//+------------------------------------------------------------------+
CTrade trade;

// Indicator Handles
int handleFastMA, handleSlowMA, handleLongMA;
int handleRSI, handleMACD, handleStoch, handleATR;
int handleSAR;
int handleHTF_FastMA, handleHTF_SlowMA;

// Buffers
double fastMA[], slowMA[], longMA[];
double rsiValues[], macdMain[], macdSignal[];
double stochMain[], stochSignal[];
double atrValues[], sarValues[];
double htfFastMA[], htfSlowMA[];

// Fibonacci Variables
struct FibonacciLevel {
   double high;
   double low;
   datetime timeHigh;
   datetime timeLow;
   bool isValid;
   bool isBullish;
   double level_0;
   double level_236;
   double level_382;
   double level_500;
   double level_618;
   double level_786;
   double level_1000;
   double level_1618;
};
FibonacciLevel currentFibo;

// Risk Management
double dailyStartBalance = 0;
datetime lastTradeDate = 0;

// Swing Detection
struct SwingPoint {
   double price;
   datetime time;
   int index;
};

// File handle for logging
int logFileHandle = INVALID_HANDLE;

//+------------------------------------------------------------------+
//| Expert initialization function                                    |
//+------------------------------------------------------------------+
int OnInit()
{
   // Initialize trade object
   trade.SetExpertMagicNumber(MagicNumber);
   trade.SetDeviationInPoints(Slippage);
   trade.SetTypeFilling(ORDER_FILLING_FOK);
   trade.SetAsyncMode(false);
   trade.LogLevel(LOG_LEVEL_ERRORS);
   
   // Initialize indicators on current timeframe
   handleFastMA = iMA(_Symbol, _Period, FastMA_Period, 0, MA_Method, MA_Price);
   handleSlowMA = iMA(_Symbol, _Period, SlowMA_Period, 0, MA_Method, MA_Price);
   handleLongMA = iMA(_Symbol, _Period, LongTermMA_Period, 0, MA_Method, MA_Price);
   handleRSI = iRSI(_Symbol, _Period, RSI_Period, PRICE_CLOSE);
   handleMACD = iMACD(_Symbol, _Period, MACD_Fast, MACD_Slow, MACD_Signal, PRICE_CLOSE);
   handleStoch = iStochastic(_Symbol, _Period, Stoch_K, Stoch_D, Stoch_Slowing, MODE_SMA, STO_LOWHIGH);
   handleATR = iATR(_Symbol, _Period, ATR_Period);
   
   if(UseParabolicExit)
      handleSAR = iSAR(_Symbol, _Period, SAR_Step, SAR_Maximum);
   
   // Initialize higher timeframe indicators if enabled
   if(UseHigherTFConfirmation) {
      handleHTF_FastMA = iMA(_Symbol, HigherTF, FastMA_Period, 0, MA_Method, MA_Price);
      handleHTF_SlowMA = iMA(_Symbol, HigherTF, SlowMA_Period, 0, MA_Method, MA_Price);
   }
   
   // Validate all handles
   if(handleFastMA == INVALID_HANDLE || handleSlowMA == INVALID_HANDLE || 
      handleLongMA == INVALID_HANDLE || handleRSI == INVALID_HANDLE ||
      handleMACD == INVALID_HANDLE || handleStoch == INVALID_HANDLE || 
      handleATR == INVALID_HANDLE) {
      Print("Error creating indicator handles!");
      return(INIT_FAILED);
   }
   
   // Set array as series
   ArraySetAsSeries(fastMA, true);
   ArraySetAsSeries(slowMA, true);
   ArraySetAsSeries(longMA, true);
   ArraySetAsSeries(rsiValues, true);
   ArraySetAsSeries(macdMain, true);
   ArraySetAsSeries(macdSignal, true);
   ArraySetAsSeries(stochMain, true);
   ArraySetAsSeries(stochSignal, true);
   ArraySetAsSeries(atrValues, true);
   ArraySetAsSeries(sarValues, true);
   ArraySetAsSeries(htfFastMA, true);
   ArraySetAsSeries(htfSlowMA, true);
   
   // Initialize daily balance tracking
   dailyStartBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   lastTradeDate = TimeCurrent();
   
   // Initialize Fibonacci
   currentFibo.isValid = false;
   
   // Initialize logging
   if(EnableLogging) {
      string filename = "SunskyxAI_FiboPro_" + _Symbol + "_" + TimeToString(TimeCurrent(), TIME_DATE) + ".csv";
      logFileHandle = FileOpen(filename, FILE_WRITE|FILE_CSV|FILE_COMMON, ",");
      if(logFileHandle != INVALID_HANDLE) {
         FileWrite(logFileHandle, "Timestamp", "Action", "Symbol", "Type", "Lots", "Price", "SL", "TP", "Profit", "Balance", "Comment");
      }
   }
   
   Print("SunskyxAI FiboPro EA initialized successfully on ", _Symbol);
   Print("Risk per trade: ", RiskPercent, "% | Risk:Reward: 1:", RiskRewardRatio);
   
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   // Release indicator handles
   if(handleFastMA != INVALID_HANDLE) IndicatorRelease(handleFastMA);
   if(handleSlowMA != INVALID_HANDLE) IndicatorRelease(handleSlowMA);
   if(handleLongMA != INVALID_HANDLE) IndicatorRelease(handleLongMA);
   if(handleRSI != INVALID_HANDLE) IndicatorRelease(handleRSI);
   if(handleMACD != INVALID_HANDLE) IndicatorRelease(handleMACD);
   if(handleStoch != INVALID_HANDLE) IndicatorRelease(handleStoch);
   if(handleATR != INVALID_HANDLE) IndicatorRelease(handleATR);
   if(handleSAR != INVALID_HANDLE) IndicatorRelease(handleSAR);
   if(handleHTF_FastMA != INVALID_HANDLE) IndicatorRelease(handleHTF_FastMA);
   if(handleHTF_SlowMA != INVALID_HANDLE) IndicatorRelease(handleHTF_SlowMA);
   
   // Clean up chart objects
   DeleteAllFibonacciObjects();
   
   // Close log file
   if(logFileHandle != INVALID_HANDLE) {
      FileClose(logFileHandle);
      logFileHandle = INVALID_HANDLE;
   }
   
   Print("SunskyxAI FiboPro EA deinitialized. Reason: ", reason);
}

//+------------------------------------------------------------------+
//| Expert tick function                                              |
//+------------------------------------------------------------------+
void OnTick()
{
   // Check if new bar
   static datetime lastBar = 0;
   datetime currentBar = iTime(_Symbol, _Period, 0);
   
   if(currentBar == lastBar) return;
   lastBar = currentBar;
   
   // Reset daily balance if new day
   CheckDailyReset();
   
   // Perform safety checks
   if(!PassSafetyChecks()) return;
   
   // Update indicators
   if(!UpdateIndicators()) return;
   
   // Manage existing positions
   ManageOpenPositions();
   
   // Check if we can open new positions
   if(CountOpenPositions() >= MaxOpenTrades) return;
   
   // Update Fibonacci levels
   if(UseFibonacci) {
      DetectSwingAndUpdateFibonacci();
   }
   
   // Generate trading signals
   int signal = AnalyzeMarket();
   
   // Execute trades based on signal
   if(signal == 1) {
      OpenBuyTrade();
   }
   else if(signal == -1) {
      OpenSellTrade();
   }
}

//+------------------------------------------------------------------+
//| Update all indicator buffers                                      |
//+------------------------------------------------------------------+
bool UpdateIndicators()
{
   // Copy indicator data
   if(CopyBuffer(handleFastMA, 0, 0, 3, fastMA) < 3) return false;
   if(CopyBuffer(handleSlowMA, 0, 0, 3, slowMA) < 3) return false;
   if(CopyBuffer(handleLongMA, 0, 0, 3, longMA) < 3) return false;
   if(CopyBuffer(handleRSI, 0, 0, 50, rsiValues) < 50) return false;
   if(CopyBuffer(handleMACD, 0, 0, 3, macdMain) < 3) return false;
   if(CopyBuffer(handleMACD, 1, 0, 3, macdSignal) < 3) return false;
   if(CopyBuffer(handleStoch, 0, 0, 3, stochMain) < 3) return false;
   if(CopyBuffer(handleStoch, 1, 0, 3, stochSignal) < 3) return false;
   if(CopyBuffer(handleATR, 0, 0, 3, atrValues) < 3) return false;
   
   if(UseParabolicExit) {
      if(CopyBuffer(handleSAR, 0, 0, 3, sarValues) < 3) return false;
   }
   
   if(UseHigherTFConfirmation) {
      if(CopyBuffer(handleHTF_FastMA, 0, 0, 3, htfFastMA) < 3) return false;
      if(CopyBuffer(handleHTF_SlowMA, 0, 0, 3, htfSlowMA) < 3) return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Market Analysis - Returns: 1=BUY, -1=SELL, 0=NO_SIGNAL           |
//+------------------------------------------------------------------+
int AnalyzeMarket()
{
   // Get current price data
   double close = iClose(_Symbol, _Period, 1);
   double open = iOpen(_Symbol, _Period, 1);
   double high = iHigh(_Symbol, _Period, 1);
   double low = iLow(_Symbol, _Period, 1);
   
   // Trend Analysis
   bool uptrendCurrent = fastMA[0] > slowMA[0];
   bool downtrendCurrent = fastMA[0] < slowMA[0];
   bool longTermUptrend = close > longMA[0];
   bool longTermDowntrend = close < longMA[0];
   
   // Higher timeframe confirmation
   bool htfUptrend = true;
   bool htfDowntrend = true;
   if(UseHigherTFConfirmation) {
      htfUptrend = htfFastMA[0] > htfSlowMA[0];
      htfDowntrend = htfFastMA[0] < htfSlowMA[0];
   }
   
   // Momentum indicators
   bool rsiOversold = rsiValues[1] < RSI_Oversold && rsiValues[0] > rsiValues[1];
   bool rsiOverbought = rsiValues[1] > RSI_Overbought && rsiValues[0] < rsiValues[1];
   bool macdBullish = macdMain[0] > macdSignal[0] && macdMain[1] <= macdSignal[1];
   bool macdBearish = macdMain[0] < macdSignal[0] && macdMain[1] >= macdSignal[1];
   bool stochOversold = stochMain[0] < Stoch_Oversold;
   bool stochOverbought = stochMain[0] > Stoch_Overbought;
   
   // Volatility check
   double currentATR = atrValues[0];
   if(MinATR_Filter > 0 && currentATR < MinATR_Filter * _Point) return 0;
   
   // Price action
   bool bullishCandle = close > open;
   bool bearishCandle = close < open;
   bool strongBullishCandle = (close - open) > (high - low) * 0.6;
   bool strongBearishCandle = (open - close) > (high - low) * 0.6;
   
   // Candle patterns
   bool bullishEngulfing = DetectBullishEngulfing();
   bool bearishEngulfing = DetectBearishEngulfing();
   bool hammer = DetectHammer();
   bool shootingStar = DetectShootingStar();
   
   // Breakout detection
   bool breakoutUp = false;
   bool breakoutDown = false;
   if(UseBreakout) {
      breakoutUp = DetectBreakout(true);
      breakoutDown = DetectBreakout(false);
   }
   
   // Divergence detection
   bool bullishDivergence = false;
   bool bearishDivergence = false;
   if(UseDivergence) {
      bullishDivergence = DetectBullishDivergence();
      bearishDivergence = DetectBearishDivergence();
   }
   
   // Fibonacci zone check
   bool inFiboBuyZone = false;
   bool inFiboSellZone = false;
   if(UseFibonacci && currentFibo.isValid) {
      inFiboBuyZone = IsInFibonacciZone(close, true);
      inFiboSellZone = IsInFibonacciZone(close, false);
   }
   
   // BUY SIGNAL LOGIC
   int buyScore = 0;
   if(uptrendCurrent) buyScore++;
   if(longTermUptrend) buyScore++;
   if(htfUptrend) buyScore++;
   if(rsiOversold) buyScore += 2;
   if(macdBullish) buyScore++;
   if(stochOversold) buyScore++;
   if(bullishCandle || strongBullishCandle) buyScore++;
   if(bullishEngulfing || hammer) buyScore += 2;
   if(breakoutUp) buyScore += 2;
   if(bullishDivergence) buyScore += 2;
   if(inFiboBuyZone) buyScore += 2;
   
   // SELL SIGNAL LOGIC
   int sellScore = 0;
   if(downtrendCurrent) sellScore++;
   if(longTermDowntrend) sellScore++;
   if(htfDowntrend) sellScore++;
   if(rsiOverbought) sellScore += 2;
   if(macdBearish) sellScore++;
   if(stochOverbought) sellScore++;
   if(bearishCandle || strongBearishCandle) sellScore++;
   if(bearishEngulfing || shootingStar) sellScore += 2;
   if(breakoutDown) sellScore += 2;
   if(bearishDivergence) sellScore += 2;
   if(inFiboSellZone) sellScore += 2;
   
   // Require minimum score for high-probability trades
   int minScore = 5;  // Adjust based on backtesting
   
   if(buyScore >= minScore && buyScore > sellScore) {
      Print("BUY Signal detected. Score: ", buyScore);
      return 1;
   }
   else if(sellScore >= minScore && sellScore > buyScore) {
      Print("SELL Signal detected. Score: ", sellScore);
      return -1;
   }
   
   return 0;
}

//+------------------------------------------------------------------+
//| Detect and Update Fibonacci Levels                                |
//+------------------------------------------------------------------+
void DetectSwingAndUpdateFibonacci()
{
   SwingPoint swingHigh = FindSwingHigh(FiboSwingBars);
   SwingPoint swingLow = FindSwingLow(FiboSwingBars);
   
   if(swingHigh.price > 0 && swingLow.price > 0) {
      // Determine if bullish or bearish setup
      bool isBullishSetup = swingLow.time > swingHigh.time;
      
      currentFibo.high = swingHigh.price;
      currentFibo.low = swingLow.price;
      currentFibo.timeHigh = swingHigh.time;
      currentFibo.timeLow = swingLow.time;
      currentFibo.isBullish = isBullishSetup;
      currentFibo.isValid = true;
      
      // Calculate Fibonacci levels
      double range = currentFibo.high - currentFibo.low;
      
      if(isBullishSetup) {
         // Bullish retracement (from low to high)
         currentFibo.level_0 = currentFibo.low;
         currentFibo.level_236 = currentFibo.low + range * 0.236;
         currentFibo.level_382 = currentFibo.low + range * 0.382;
         currentFibo.level_500 = currentFibo.low + range * 0.500;
         currentFibo.level_618 = currentFibo.low + range * 0.618;
         currentFibo.level_786 = currentFibo.low + range * 0.786;
         currentFibo.level_1000 = currentFibo.high;
         currentFibo.level_1618 = currentFibo.high + range * 0.618;
      } else {
         // Bearish retracement (from high to low)
         currentFibo.level_0 = currentFibo.high;
         currentFibo.level_236 = currentFibo.high - range * 0.236;
         currentFibo.level_382 = currentFibo.high - range * 0.382;
         currentFibo.level_500 = currentFibo.high - range * 0.500;
         currentFibo.level_618 = currentFibo.high - range * 0.618;
         currentFibo.level_786 = currentFibo.high - range * 0.786;
         currentFibo.level_1000 = currentFibo.low;
         currentFibo.level_1618 = currentFibo.low - range * 0.618;
      }
      
      // Draw Fibonacci on chart
      if(DrawFibonacci) {
         DrawFibonacciOnChart();
      }
   }
}

//+------------------------------------------------------------------+
//| Find Swing High                                                   |
//+------------------------------------------------------------------+
SwingPoint FindSwingHigh(int lookback)
{
   SwingPoint swing;
   swing.price = 0;
   swing.time = 0;
   swing.index = -1;
   
   double highestHigh = 0;
   int highestIndex = -1;
   
   for(int i = lookback; i < lookback * 3; i++) {
      double high = iHigh(_Symbol, _Period, i);
      bool isSwingHigh = true;
      
      // Check if it's higher than surrounding bars
      for(int j = 1; j <= lookback; j++) {
         if(i - j >= 0 && high <= iHigh(_Symbol, _Period, i - j)) isSwingHigh = false;
         if(high <= iHigh(_Symbol, _Period, i + j)) isSwingHigh = false;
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
SwingPoint FindSwingLow(int lookback)
{
   SwingPoint swing;
   swing.price = 0;
   swing.time = 0;
   swing.index = -1;
   
   double lowestLow = DBL_MAX;
   int lowestIndex = -1;
   
   for(int i = lookback; i < lookback * 3; i++) {
      double low = iLow(_Symbol, _Period, i);
      bool isSwingLow = true;
      
      // Check if it's lower than surrounding bars
      for(int j = 1; j <= lookback; j++) {
         if(i - j >= 0 && low >= iLow(_Symbol, _Period, i - j)) isSwingLow = false;
         if(low >= iLow(_Symbol, _Period, i + j)) isSwingLow = false;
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
//| Check if price is in Fibonacci entry zone                         |
//+------------------------------------------------------------------+
bool IsInFibonacciZone(double price, bool forBuy)
{
   if(!currentFibo.isValid) return false;
   
   double minLevel = currentFibo.level_382;
   double maxLevel = currentFibo.level_618;
   
   if(forBuy && currentFibo.isBullish) {
      return (price >= minLevel && price <= maxLevel);
   }
   else if(!forBuy && !currentFibo.isBullish) {
      return (price <= minLevel && price >= maxLevel);
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Draw Fibonacci on Chart                                           |
//+------------------------------------------------------------------+
void DrawFibonacciOnChart()
{
   string objName = "Fibo_" + TimeToString(TimeCurrent());
   
   if(ObjectCreate(0, objName, OBJ_FIBO, 0, currentFibo.timeLow, currentFibo.low, 
                   currentFibo.timeHigh, currentFibo.high)) {
      ObjectSetInteger(0, objName, OBJPROP_COLOR, clrYellow);
      ObjectSetInteger(0, objName, OBJPROP_WIDTH, 2);
      ObjectSetInteger(0, objName, OBJPROP_BACK, true);
   }
}

//+------------------------------------------------------------------+
//| Delete all Fibonacci objects                                      |
//+------------------------------------------------------------------+
void DeleteAllFibonacciObjects()
{
   int total = ObjectsTotal(0);
   for(int i = total - 1; i >= 0; i--) {
      string name = ObjectName(0, i);
      if(StringFind(name, "Fibo_") >= 0) {
         ObjectDelete(0, name);
      }
   }
}

//+------------------------------------------------------------------+
//| Detect Bullish Engulfing Pattern                                  |
//+------------------------------------------------------------------+
bool DetectBullishEngulfing()
{
   if(!UseCandlePatterns) return false;
   
   double open1 = iOpen(_Symbol, _Period, 1);
   double close1 = iClose(_Symbol, _Period, 1);
   double open2 = iOpen(_Symbol, _Period, 2);
   double close2 = iClose(_Symbol, _Period, 2);
   
   // Previous candle bearish, current candle bullish
   bool prevBearish = close2 < open2;
   bool currBullish = close1 > open1;
   
   // Current candle engulfs previous
   bool engulfs = close1 > open2 && open1 < close2;
   
   return (prevBearish && currBullish && engulfs);
}

//+------------------------------------------------------------------+
//| Detect Bearish Engulfing Pattern                                  |
//+------------------------------------------------------------------+
bool DetectBearishEngulfing()
{
   if(!UseCandlePatterns) return false;
   
   double open1 = iOpen(_Symbol, _Period, 1);
   double close1 = iClose(_Symbol, _Period, 1);
   double open2 = iOpen(_Symbol, _Period, 2);
   double close2 = iClose(_Symbol, _Period, 2);
   
   // Previous candle bullish, current candle bearish
   bool prevBullish = close2 > open2;
   bool currBearish = close1 < open1;
   
   // Current candle engulfs previous
   bool engulfs = close1 < open2 && open1 > close2;
   
   return (prevBullish && currBearish && engulfs);
}

//+------------------------------------------------------------------+
//| Detect Hammer Pattern                                             |
//+------------------------------------------------------------------+
bool DetectHammer()
{
   if(!UseCandlePatterns) return false;
   
   double open = iOpen(_Symbol, _Period, 1);
   double close = iClose(_Symbol, _Period, 1);
   double high = iHigh(_Symbol, _Period, 1);
   double low = iLow(_Symbol, _Period, 1);
   
   double body = MathAbs(close - open);
   double upperShadow = high - MathMax(open, close);
   double lowerShadow = MathMin(open, close) - low;
   double totalRange = high - low;
   
   // Small body, long lower shadow, small upper shadow
   bool smallBody = body < totalRange * 0.3;
   bool longLowerShadow = lowerShadow > body * 2;
   bool smallUpperShadow = upperShadow < body * 0.5;
   
   return (smallBody && longLowerShadow && smallUpperShadow);
}

//+------------------------------------------------------------------+
//| Detect Shooting Star Pattern                                      |
//+------------------------------------------------------------------+
bool DetectShootingStar()
{
   if(!UseCandlePatterns) return false;
   
   double open = iOpen(_Symbol, _Period, 1);
   double close = iClose(_Symbol, _Period, 1);
   double high = iHigh(_Symbol, _Period, 1);
   double low = iLow(_Symbol, _Period, 1);
   
   double body = MathAbs(close - open);
   double upperShadow = high - MathMax(open, close);
   double lowerShadow = MathMin(open, close) - low;
   double totalRange = high - low;
   
   // Small body, long upper shadow, small lower shadow
   bool smallBody = body < totalRange * 0.3;
   bool longUpperShadow = upperShadow > body * 2;
   bool smallLowerShadow = lowerShadow < body * 0.5;
   
   return (smallBody && longUpperShadow && smallLowerShadow);
}

//+------------------------------------------------------------------+
//| Detect Breakout                                                   |
//+------------------------------------------------------------------+
bool DetectBreakout(bool bullish)
{
   double currentClose = iClose(_Symbol, _Period, 1);
   
   if(bullish) {
      double highestHigh = iHigh(_Symbol, _Period, iHighest(_Symbol, _Period, MODE_HIGH, BreakoutBars, 2));
      return currentClose > highestHigh;
   } else {
      double lowestLow = iLow(_Symbol, _Period, iLowest(_Symbol, _Period, MODE_LOW, BreakoutBars, 2));
      return currentClose < lowestLow;
   }
}

//+------------------------------------------------------------------+
//| Detect Bullish RSI Divergence                                     |
//+------------------------------------------------------------------+
bool DetectBullishDivergence()
{
   // Find two consecutive lows in price
   int low1_idx = -1, low2_idx = -1;
   double low1_price = DBL_MAX, low2_price = DBL_MAX;
   double low1_rsi = 0, low2_rsi = 0;
   
   // Find first low
   for(int i = 5; i < DivergenceLookback; i++) {
      double low = iLow(_Symbol, _Period, i);
      bool isSwingLow = true;
      
      for(int j = 1; j <= 3; j++) {
         if(low >= iLow(_Symbol, _Period, i - j) || low >= iLow(_Symbol, _Period, i + j))
            isSwingLow = false;
      }
      
      if(isSwingLow && low < low1_price) {
         low1_price = low;
         low1_idx = i;
         low1_rsi = rsiValues[i];
         break;
      }
   }
   
   // Find second low
   if(low1_idx > 0) {
      for(int i = low1_idx + 5; i < DivergenceLookback; i++) {
         double low = iLow(_Symbol, _Period, i);
         bool isSwingLow = true;
         
         for(int j = 1; j <= 3; j++) {
            if(low >= iLow(_Symbol, _Period, i - j) || low >= iLow(_Symbol, _Period, i + j))
               isSwingLow = false;
         }
         
         if(isSwingLow) {
            low2_price = low;
            low2_idx = i;
            low2_rsi = rsiValues[i];
            break;
         }
      }
   }
   
   // Check for bullish divergence: lower low in price, higher low in RSI
   if(low1_idx > 0 && low2_idx > 0) {
      if(low1_price < low2_price && low1_rsi > low2_rsi) {
         return true;
      }
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Detect Bearish RSI Divergence                                     |
//+------------------------------------------------------------------+
bool DetectBearishDivergence()
{
   // Find two consecutive highs in price
   int high1_idx = -1, high2_idx = -1;
   double high1_price = 0, high2_price = 0;
   double high1_rsi = 0, high2_rsi = 0;
   
   // Find first high
   for(int i = 5; i < DivergenceLookback; i++) {
      double high = iHigh(_Symbol, _Period, i);
      bool isSwingHigh = true;
      
      for(int j = 1; j <= 3; j++) {
         if(high <= iHigh(_Symbol, _Period, i - j) || high <= iHigh(_Symbol, _Period, i + j))
            isSwingHigh = false;
      }
      
      if(isSwingHigh && high > high1_price) {
         high1_price = high;
         high1_idx = i;
         high1_rsi = rsiValues[i];
         break;
      }
   }
   
   // Find second high
   if(high1_idx > 0) {
      for(int i = high1_idx + 5; i < DivergenceLookback; i++) {
         double high = iHigh(_Symbol, _Period, i);
         bool isSwingHigh = true;
         
         for(int j = 1; j <= 3; j++) {
            if(high <= iHigh(_Symbol, _Period, i - j) || high <= iHigh(_Symbol, _Period, i + j))
               isSwingHigh = false;
         }
         
         if(isSwingHigh) {
            high2_price = high;
            high2_idx = i;
            high2_rsi = rsiValues[i];
            break;
         }
      }
   }
   
   // Check for bearish divergence: higher high in price, lower high in RSI
   if(high1_idx > 0 && high2_idx > 0) {
      if(high1_price > high2_price && high1_rsi < high2_rsi) {
         return true;
      }
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Open Buy Trade                                                    |
//+------------------------------------------------------------------+
void OpenBuyTrade()
{
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double atr = atrValues[0];
   
   // Calculate Stop Loss
   double slDistance = atr * ATR_Multiplier_SL;
   double sl = ask - slDistance;
   
   // Use Fibonacci SL if enabled
   if(UseFiboSL && currentFibo.isValid && currentFibo.isBullish) {
      sl = MathMin(sl, currentFibo.level_0);
   }
   
   // Calculate Take Profit based on Risk:Reward
   double tpDistance = slDistance * RiskRewardRatio;
   double tp = ask + tpDistance;
   
   // Use Fibonacci TP if enabled
   if(UseFiboTP && currentFibo.isValid && currentFibo.isBullish) {
      tp = MathMax(tp, currentFibo.level_1618);
   }
   
   // Normalize prices
   sl = NormalizeDouble(sl, _Digits);
   tp = NormalizeDouble(tp, _Digits);
   
   // Calculate lot size
   double lots = CalculateLotSize(ask - sl);
   
   if(lots < MinLotSize) lots = MinLotSize;
   if(lots > MaxLotSize) lots = MaxLotSize;
   
   // Open trade
   if(trade.Buy(lots, _Symbol, ask, sl, tp, TradeComment)) {
      Print("BUY order opened: Lots=", lots, " Price=", ask, " SL=", sl, " TP=", tp);
      LogTrade("OPEN", "BUY", lots, ask, sl, tp, 0);
   } else {
      Print("Error opening BUY order: ", trade.ResultRetcodeDescription());
   }
}

//+------------------------------------------------------------------+
//| Open Sell Trade                                                   |
//+------------------------------------------------------------------+
void OpenSellTrade()
{
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double atr = atrValues[0];
   
   // Calculate Stop Loss
   double slDistance = atr * ATR_Multiplier_SL;
   double sl = bid + slDistance;
   
   // Use Fibonacci SL if enabled
   if(UseFiboSL && currentFibo.isValid && !currentFibo.isBullish) {
      sl = MathMax(sl, currentFibo.level_0);
   }
   
   // Calculate Take Profit based on Risk:Reward
   double tpDistance = slDistance * RiskRewardRatio;
   double tp = bid - tpDistance;
   
   // Use Fibonacci TP if enabled
   if(UseFiboTP && currentFibo.isValid && !currentFibo.isBullish) {
      tp = MathMin(tp, currentFibo.level_1618);
   }
   
   // Normalize prices
   sl = NormalizeDouble(sl, _Digits);
   tp = NormalizeDouble(tp, _Digits);
   
   // Calculate lot size
   double lots = CalculateLotSize(sl - bid);
   
   if(lots < MinLotSize) lots = MinLotSize;
   if(lots > MaxLotSize) lots = MaxLotSize;
   
   // Open trade
   if(trade.Sell(lots, _Symbol, bid, sl, tp, TradeComment)) {
      Print("SELL order opened: Lots=", lots, " Price=", bid, " SL=", sl, " TP=", tp);
      LogTrade("OPEN", "SELL", lots, bid, sl, tp, 0);
   } else {
      Print("Error opening SELL order: ", trade.ResultRetcodeDescription());
   }
}

//+------------------------------------------------------------------+
//| Calculate Lot Size based on Risk                                  |
//+------------------------------------------------------------------+
double CalculateLotSize(double slDistance)
{
   double accountSize = UseEquityForRisk ? AccountInfoDouble(ACCOUNT_EQUITY) : AccountInfoDouble(ACCOUNT_BALANCE);
   double riskAmount = accountSize * (RiskPercent / 100.0);
   
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   
   double slInTicks = slDistance / tickSize;
   double lots = riskAmount / (slInTicks * tickValue);
   
   // Normalize to lot step
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   lots = MathFloor(lots / lotStep) * lotStep;
   
   return lots;
}

//+------------------------------------------------------------------+
//| Manage Open Positions                                             |
//+------------------------------------------------------------------+
void ManageOpenPositions()
{
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong ticket = PositionGetTicket(i);
      if(ticket <= 0) continue;
      
      if(PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      if(PositionGetInteger(POSITION_MAGIC) != MagicNumber) continue;
      
      double positionOpenPrice = PositionGetDouble(POSITION_PRICE_OPEN);
      double positionSL = PositionGetDouble(POSITION_SL);
      double positionTP = PositionGetDouble(POSITION_TP);
      ENUM_POSITION_TYPE positionType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
      
      double currentPrice = (positionType == POSITION_TYPE_BUY) ? 
                            SymbolInfoDouble(_Symbol, SYMBOL_BID) : 
                            SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      
      double profitPips = 0;
      if(positionType == POSITION_TYPE_BUY) {
         profitPips = (currentPrice - positionOpenPrice) / _Point;
      } else {
         profitPips = (positionOpenPrice - currentPrice) / _Point;
      }
      
      // Move to Breakeven
      if(UseBreakeven && profitPips >= BreakevenPips) {
         if((positionType == POSITION_TYPE_BUY && positionSL < positionOpenPrice) ||
            (positionType == POSITION_TYPE_SELL && positionSL > positionOpenPrice)) {
            
            double newSL = positionOpenPrice;
            if(positionType == POSITION_TYPE_BUY) {
               newSL += BreakevenOffset * _Point;
            } else {
               newSL -= BreakevenOffset * _Point;
            }
            
            newSL = NormalizeDouble(newSL, _Digits);
            if(trade.PositionModify(ticket, newSL, positionTP)) {
               Print("Position moved to breakeven. Ticket: ", ticket);
            }
         }
      }
      
      // Trailing Stop
      if(UseTrailing && profitPips >= TrailingStart) {
         double newSL = 0;
         
         if(positionType == POSITION_TYPE_BUY) {
            newSL = currentPrice - TrailingStop * _Point;
            newSL = NormalizeDouble(newSL, _Digits);
            
            if(newSL > positionSL && newSL > positionOpenPrice) {
               if(trade.PositionModify(ticket, newSL, positionTP)) {
                  Print("Trailing stop updated for BUY. Ticket: ", ticket, " New SL: ", newSL);
               }
            }
         } else {
            newSL = currentPrice + TrailingStop * _Point;
            newSL = NormalizeDouble(newSL, _Digits);
            
            if(newSL < positionSL && newSL < positionOpenPrice) {
               if(trade.PositionModify(ticket, newSL, positionTP)) {
                  Print("Trailing stop updated for SELL. Ticket: ", ticket, " New SL: ", newSL);
               }
            }
         }
      }
      
      // Parabolic SAR Exit
      if(UseParabolicExit) {
         double sar = sarValues[0];
         bool exitSignal = false;
         
         if(positionType == POSITION_TYPE_BUY && currentPrice < sar) {
            exitSignal = true;
         } else if(positionType == POSITION_TYPE_SELL && currentPrice > sar) {
            exitSignal = true;
         }
         
         if(exitSignal) {
            if(trade.PositionClose(ticket)) {
               Print("Position closed by Parabolic SAR. Ticket: ", ticket);
               double profit = PositionGetDouble(POSITION_PROFIT);
               LogTrade("CLOSE", positionType == POSITION_TYPE_BUY ? "BUY" : "SELL", 
                       PositionGetDouble(POSITION_VOLUME), currentPrice, 0, 0, profit);
            }
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Count open positions for this EA                                  |
//+------------------------------------------------------------------+
int CountOpenPositions()
{
   int count = 0;
   for(int i = 0; i < PositionsTotal(); i++) {
      ulong ticket = PositionGetTicket(i);
      if(ticket <= 0) continue;
      
      if(PositionGetString(POSITION_SYMBOL) == _Symbol && 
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
   // Check minimum equity
   if(AccountInfoDouble(ACCOUNT_EQUITY) < MinEquity) {
      Print("Equity below minimum. Trading disabled.");
      return false;
   }
   
   // Check daily loss limit
   double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   double dailyLoss = dailyStartBalance - currentBalance;
   double maxLoss = dailyStartBalance * (MaxDailyLoss / 100.0);
   
   if(dailyLoss >= maxLoss) {
      Print("Daily loss limit reached. Trading disabled for today.");
      return false;
   }
   
   // Check spread
   double spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD) * _Point;
   double spreadPips = spread / _Point / 10.0;
   
   if(spreadPips > MaxSpreadPips) {
      Print("Spread too high: ", spreadPips, " pips. Trade skipped.");
      return false;
   }
   
   // Check time filter
   if(UseTimeFilter) {
      MqlDateTime dt;
      TimeToStruct(TimeCurrent(), dt);
      
      if(dt.hour < StartHour || dt.hour >= EndHour) {
         return false;
      }
   }
   
   // Check day of week filter
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   
   switch(dt.day_of_week) {
      case 1: if(!TradeMon) return false; break;
      case 2: if(!TradeTue) return false; break;
      case 3: if(!TradWed) return false; break;
      case 4: if(!TradeThu) return false; break;
      case 5: if(!TradeFri) return false; break;
      default: return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Reset daily balance tracking                                      |
//+------------------------------------------------------------------+
void CheckDailyReset()
{
   MqlDateTime currentTime, lastTime;
   TimeToStruct(TimeCurrent(), currentTime);
   TimeToStruct(lastTradeDate, lastTime);
   
   if(currentTime.day != lastTime.day || currentTime.mon != lastTime.mon || currentTime.year != lastTime.year) {
      dailyStartBalance = AccountInfoDouble(ACCOUNT_BALANCE);
      lastTradeDate = TimeCurrent();
      Print("Daily balance reset. New starting balance: ", dailyStartBalance);
   }
}

//+------------------------------------------------------------------+
//| Log trade to CSV file                                             |
//+------------------------------------------------------------------+
void LogTrade(string action, string type, double lots, double price, double sl, double tp, double profit)
{
   if(!EnableLogging || logFileHandle == INVALID_HANDLE) return;
   
   string timestamp = TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS);
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   
   FileWrite(logFileHandle, timestamp, action, _Symbol, type, lots, price, sl, tp, profit, balance, TradeComment);
   FileFlush(logFileHandle);
}

//+------------------------------------------------------------------+
