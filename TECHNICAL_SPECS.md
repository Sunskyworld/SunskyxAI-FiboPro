# 🔧 Technical Specifications - SunskyxAI FiboPro

## 📋 System Architecture

### Platform Details
- **Platform**: MetaTrader 5
- **Language**: MQL5 (MetaQuotes Language 5)
- **Compilation Mode**: Strict
- **Trade Class**: CTrade (MQL5 Standard Library)
- **Event Model**: OnTick() - New bar detection
- **Fill Policy**: FOK (Fill or Kill)

### Code Structure
```
SunskyxAI_FiboPro.mq5
├── Input Parameters (organized in groups)
├── Global Variables & Structures
├── OnInit() - Initialization
├── OnDeinit() - Cleanup
├── OnTick() - Main execution loop
├── Market Analysis Engine
├── Fibonacci Module
├── Price Action Module
├── Divergence Detection
├── Trade Execution
├── Trade Management
└── Utility Functions
```

---

## 📊 Indicator Implementation

### Active Indicators

| Indicator | Handle Type | Purpose | Buffer Count |
|-----------|------------|---------|--------------|
| Fast MA | iMA() | Short-term trend | 1 |
| Slow MA | iMA() | Medium-term trend | 1 |
| Long MA | iMA() | Long-term filter | 1 |
| RSI | iRSI() | Momentum & divergence | 1 |
| MACD | iMACD() | Trend momentum | 2 (Main + Signal) |
| Stochastic | iStochastic() | Overbought/Oversold | 2 (%K + %D) |
| ATR | iATR() | Volatility & SL sizing | 1 |
| SAR (optional) | iSAR() | Trailing exit | 1 |
| HTF MA (optional) | iMA() | Higher TF confirmation | 2 |

**Total Handles**: 8-10 (depending on options)

### Buffer Management
- All buffers set as series: `ArraySetAsSeries(buffer, true)`
- Buffer index 0 = current bar, 1 = previous bar
- Minimum copy size: 3 bars (current + 2 historical)
- Divergence buffer: 50 bars for pattern detection

---

## 🧮 Signal Scoring Algorithm

### Score Calculation Matrix

```cpp
int AnalyzeMarket() {
    int buyScore = 0;
    int sellScore = 0;
    
    // Trend Components (Max: 3 points)
    if (uptrendCurrent) buyScore += 1;
    if (longTermUptrend) buyScore += 1;
    if (htfUptrend) buyScore += 1;
    
    // Momentum Components (Max: 4 points)
    if (rsiOversold) buyScore += 2;        // Heavy weight
    if (macdBullish) buyScore += 1;
    if (stochOversold) buyScore += 1;
    
    // Price Action (Max: 3 points)
    if (bullishCandle) buyScore += 1;
    if (bullishPattern) buyScore += 2;     // Heavy weight
    
    // Structure (Max: 4 points)
    if (breakoutUp) buyScore += 2;
    if (bullishDivergence) buyScore += 2;
    
    // Fibonacci (Max: 2 points)
    if (inFiboBuyZone) buyScore += 2;
    
    // Threshold check
    if (buyScore >= minScore && buyScore > sellScore)
        return 1;  // BUY
    
    // Same logic for SELL...
}
```

### Threshold Tuning

**Default**: `minScore = 5`

**Recommended ranges**:
- Conservative (fewer, higher quality): 7-8
- Moderate (balanced): 5-6
- Aggressive (more signals): 3-4

**Code Location**: Line ~835 in AnalyzeMarket() function

---

## 📐 Fibonacci Calculation Engine

### Swing Detection Algorithm

```cpp
SwingPoint FindSwingHigh(int lookback) {
    // Scans 3x lookback period
    for (i = lookback to lookback*3) {
        // Validates against surrounding bars
        for (j = 1 to lookback) {
            if high[i] <= high[i-j] OR high[i] <= high[i+j]
                reject; // Not a swing high
        }
        // Keep highest valid swing
    }
}
```

### Fibonacci Level Calculation

**Bullish Setup** (Low to High):
```
Level 0.0%   = Low
Level 23.6%  = Low + Range × 0.236
Level 38.2%  = Low + Range × 0.382  ← Entry zone min
Level 50.0%  = Low + Range × 0.500
Level 61.8%  = Low + Range × 0.618  ← Entry zone max
Level 78.6%  = Low + Range × 0.786
Level 100%   = High
Level 161.8% = High + Range × 0.618 ← TP target
```

**Bearish Setup** (High to Low): Inverted calculation

### Entry Zone Logic

```cpp
bool IsInFibonacciZone(double price, bool forBuy) {
    if (!currentFibo.isValid) return false;
    
    double minLevel = currentFibo.level_382;  // 38.2%
    double maxLevel = currentFibo.level_618;  // 61.8%
    
    if (forBuy && currentFibo.isBullish)
        return (price >= minLevel && price <= maxLevel);
}
```

**"Golden Zone"**: 38.2% - 61.8% retracement

---

## 🎯 Position Sizing Algorithm

### Risk-Based Calculation

```cpp
double CalculateLotSize(double slDistance) {
    // Step 1: Determine account size
    double accountSize = UseEquityForRisk ? 
                         AccountEquity() : AccountBalance();
    
    // Step 2: Calculate risk amount in currency
    double riskAmount = accountSize × (RiskPercent / 100.0);
    
    // Step 3: Get symbol specifications
    double tickValue = SymbolInfoDouble(SYMBOL_TRADE_TICK_VALUE);
    double tickSize = SymbolInfoDouble(SYMBOL_TRADE_TICK_SIZE);
    
    // Step 4: Calculate SL in ticks
    double slInTicks = slDistance / tickSize;
    
    // Step 5: Calculate lot size
    double lots = riskAmount / (slInTicks × tickValue);
    
    // Step 6: Normalize to lot step
    double lotStep = SymbolInfoDouble(SYMBOL_VOLUME_STEP);
    lots = MathFloor(lots / lotStep) × lotStep;
    
    // Step 7: Apply limits
    lots = MathMax(lots, MinLotSize);
    lots = MathMin(lots, MaxLotSize);
    
    return lots;
}
```

### Example Calculation

**Account**: $10,000  
**Risk**: 2% = $200  
**Symbol**: EURUSD  
**SL Distance**: 50 pips (0.0050)  
**Tick Value**: $1 per pip per standard lot  
**Lot Step**: 0.01  

```
slInTicks = 0.0050 / 0.0001 = 50 ticks (pips)
lots = $200 / (50 × $1) = 4.0 lots
Normalized = 4.0 lots (0.01 standard lots)
```

---

## 🛡️ Stop Loss & Take Profit Calculation

### ATR-Based Stop Loss

```cpp
double CalculateStopLoss(bool isBuy) {
    double atr = atrValues[0];
    double slDistance = atr × ATR_Multiplier_SL;
    
    if (isBuy) {
        double sl = Ask - slDistance;
        // Fibonacci override (tighter)
        if (UseFiboSL && currentFibo.isValid)
            sl = MathMax(sl, currentFibo.level_0);
        return NormalizeDouble(sl, _Digits);
    }
}
```

### Risk:Reward Based Take Profit

```cpp
double CalculateTakeProfit(bool isBuy, double slDistance) {
    double tpDistance = slDistance × RiskRewardRatio;
    
    if (isBuy) {
        double tp = Ask + tpDistance;
        // Fibonacci extension override (farther)
        if (UseFiboTP && currentFibo.isValid)
            tp = MathMax(tp, currentFibo.level_1618);
        return NormalizeDouble(tp, _Digits);
    }
}
```

**Example**:
- Entry: 1.1000
- SL: 1.0950 (50 pips)
- RR Ratio: 2.0
- TP: 1.1100 (100 pips)
- Risk: $100 → Potential Profit: $200

---

## 🔄 Trade Management System

### Breakeven Logic

```cpp
void MoveToBreakeven(ulong ticket) {
    double profitPips = CurrentProfit_InPips(ticket);
    
    if (profitPips >= BreakevenPips) {
        double currentSL = PositionGetDouble(POSITION_SL);
        double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
        
        // Check if not already at breakeven
        if (IsBuy && currentSL < openPrice) {
            double newSL = openPrice + BreakevenOffset × _Point;
            trade.PositionModify(ticket, newSL, currentTP);
        }
    }
}
```

**Trigger**: When profit reaches BreakevenPips  
**Action**: Move SL to Entry + Offset  
**Protection**: Locks in small profit, prevents full loss

### Trailing Stop Logic

```cpp
void UpdateTrailingStop(ulong ticket) {
    double profitPips = CurrentProfit_InPips(ticket);
    
    if (profitPips >= TrailingStart) {
        if (IsBuy) {
            double newSL = CurrentPrice - TrailingStop × _Point;
            
            // Only move SL up, never down
            if (newSL > currentSL && newSL > openPrice) {
                trade.PositionModify(ticket, newSL, currentTP);
            }
        }
    }
}
```

**Activation**: When profit reaches TrailingStart  
**Distance**: TrailingStop pips from current price  
**Update**: Only moves in favorable direction  
**Step Control**: TrailingStep prevents too frequent updates

---

## 📊 Price Action Pattern Detection

### Bullish Engulfing

```cpp
bool DetectBullishEngulfing() {
    // Previous bar
    bool prevBearish = Close[2] < Open[2];
    
    // Current bar
    bool currBullish = Close[1] > Open[1];
    
    // Engulfing condition
    bool engulfs = Close[1] > Open[2] && Open[1] < Close[2];
    
    return (prevBearish && currBullish && engulfs);
}
```

**Visual**:
```
Bar 2: ▼ (Bearish)
Bar 1: ▲ (Bullish, engulfs Bar 2)
Signal: Potential reversal up
```

### Hammer Pattern

```cpp
bool DetectHammer() {
    double body = |Close - Open|;
    double upperShadow = High - Max(Open, Close);
    double lowerShadow = Min(Open, Close) - Low;
    double totalRange = High - Low;
    
    // Pattern rules
    bool smallBody = body < totalRange × 0.3;
    bool longLowerShadow = lowerShadow > body × 2;
    bool smallUpperShadow = upperShadow < body × 0.5;
    
    return (smallBody && longLowerShadow && smallUpperShadow);
}
```

**Characteristics**:
- Small body (< 30% of range)
- Long lower shadow (> 2× body)
- Small upper shadow (< 0.5× body)
- Signals rejection of lower prices

---

## 🔍 Divergence Detection Algorithm

### Bullish Divergence (Reversal Up)

```cpp
bool DetectBullishDivergence() {
    // Find two consecutive swing lows in price
    SwingLow1 = FindSwingLow(recent);
    SwingLow2 = FindSwingLow(older);
    
    // Get RSI values at those swing points
    RSI1 = rsiValues[SwingLow1.index];
    RSI2 = rsiValues[SwingLow2.index];
    
    // Divergence condition
    if (SwingLow1.price < SwingLow2.price &&  // Lower low in price
        RSI1 > RSI2) {                         // Higher low in RSI
        return true;  // Bullish divergence
    }
}
```

**Interpretation**:
- Price making lower lows (bearish)
- RSI making higher lows (bullish momentum building)
- Indicates potential reversal upward

---

## 🛡️ Safety Systems

### Daily Loss Protection

```cpp
void CheckDailyReset() {
    if (NewDay()) {
        dailyStartBalance = AccountBalance();
    }
    
    double dailyLoss = dailyStartBalance - AccountBalance();
    double maxLoss = dailyStartBalance × (MaxDailyLoss / 100.0);
    
    if (dailyLoss >= maxLoss) {
        Print("Daily loss limit reached!");
        return false;  // Block new trades
    }
}
```

### Spread Filter

```cpp
bool CheckSpread() {
    double spread = SymbolInfoInteger(SYMBOL_SPREAD) × _Point;
    double spreadPips = spread / _Point / 10.0;
    
    if (spreadPips > MaxSpreadPips) {
        Print("Spread too high: ", spreadPips, " pips");
        return false;
    }
}
```

### Time Filter

```cpp
bool CheckTimeFilter() {
    if (!UseTimeFilter) return true;
    
    MqlDateTime dt;
    TimeToStruct(TimeCurrent(), dt);
    
    // Check hour
    if (dt.hour < StartHour || dt.hour >= EndHour)
        return false;
    
    // Check day of week
    switch (dt.day_of_week) {
        case 1: return TradeMon;
        case 2: return TradeTue;
        // ... etc
    }
}
```

---

## 📁 Data Logging System

### CSV Format

```
Timestamp,Action,Symbol,Type,Lots,Price,SL,TP,Profit,Balance,Comment
2025-01-15 10:30:45,OPEN,EURUSD,BUY,0.10,1.1000,1.0950,1.1100,0,10000.00,SunskyxAI_FiboPro
2025-01-15 14:25:12,CLOSE,EURUSD,BUY,0.10,1.1100,1.0950,1.1100,100.00,10100.00,SunskyxAI_FiboPro
```

### Log Function

```cpp
void LogTrade(string action, string type, double lots, 
              double price, double sl, double tp, double profit) {
    if (!EnableLogging) return;
    
    string timestamp = TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS);
    double balance = AccountBalance();
    
    FileWrite(logFileHandle, 
              timestamp, action, _Symbol, type, lots, 
              price, sl, tp, profit, balance, TradeComment);
    FileFlush(logFileHandle);
}
```

---

## ⚡ Performance Optimization

### Efficiency Features

1. **New Bar Detection**: Only processes on new bars
   ```cpp
   static datetime lastBar = 0;
   if (currentBar == lastBar) return;
   lastBar = currentBar;
   ```

2. **Early Termination**: Safety checks before analysis
   ```cpp
   if (!PassSafetyChecks()) return;
   if (CountOpenPositions() >= MaxOpenTrades) return;
   ```

3. **Buffer Pre-allocation**: All arrays allocated once in OnInit()

4. **Minimal Object Creation**: Reuses structures

5. **Efficient Indicator Calls**: Single CopyBuffer() per indicator

### Memory Usage

**Estimated RAM**: < 5 MB per instance
- Indicator handles: 10 × ~100 KB = 1 MB
- Buffers: 50 bars × 12 indicators × 8 bytes = 4.8 KB
- Structures: < 1 KB

---

## 🔧 Customization Points

### Easy Modifications

**1. Change Minimum Score** (Line ~835):
```cpp
int minScore = 5;  // Change to 3-8
```

**2. Add Custom Indicator**:
```cpp
// In OnInit()
int handleCustom = iCustomIndicator(_Symbol, _Period, ...);

// In AnalyzeMarket()
if (customCondition) buyScore += 2;
```

**3. Modify Fibonacci Levels**:
```cpp
// Change entry zone
double FiboEntryMin = 50.0;  // Instead of 38.2
double FiboEntryMax = 78.6;  // Instead of 61.8
```

**4. Add News Filter**:
```cpp
// In PassSafetyChecks()
if (IsNewsTime()) return false;
```

---

## 📊 Backtesting Optimization

### Genetic Algorithm Settings

**Recommended Parameters to Optimize**:

| Parameter | Range | Step | Priority |
|-----------|-------|------|----------|
| FastMA_Period | 10-30 | 2 | High |
| SlowMA_Period | 30-70 | 5 | High |
| RSI_Period | 10-20 | 2 | Medium |
| ATR_Multiplier_SL | 1.5-3.5 | 0.5 | High |
| RiskRewardRatio | 1.5-3.5 | 0.5 | High |
| BreakevenPips | 10-40 | 5 | Medium |
| TrailingStop | 10-40 | 5 | Medium |
| minScore | 3-8 | 1 | High |

**Optimization Method**: Genetic Algorithm  
**Generations**: 30-50  
**Population**: 50-100  
**Fitness**: Complex Criterion (Profit Factor + Recovery Factor)

---

## 🧪 Testing Standards

### Minimum Backtest Requirements

- **Duration**: 12 months minimum
- **Data Quality**: Real ticks or M1 tick data
- **Slippage**: 3-5 points
- **Commission**: Broker-realistic (e.g., $7/lot)
- **Spread**: Variable, realistic
- **Initial Deposit**: $10,000 minimum

### Key Metrics

```
✅ Total Trades: > 100
✅ Win Rate: > 60%
✅ Profit Factor: > 1.5
✅ Sharpe Ratio: > 1.0
✅ Recovery Factor: > 3.0
✅ Max Drawdown: < 20%
✅ Max Consecutive Losses: < 5
```

---

## 🔐 Security Features

- ✅ **Magic Number Isolation**: Prevents interference with other EAs
- ✅ **Symbol Validation**: Only trades intended symbol
- ✅ **No Martingale**: Fixed risk per trade
- ✅ **No Grid**: Single position per signal
- ✅ **Emergency Stop**: Daily loss limit
- ✅ **Spread Protection**: Refuses bad execution conditions

---

## 📝 Code Standards

- ✅ **Strict Mode**: `#property strict`
- ✅ **Naming Convention**: camelCase for variables, PascalCase for functions
- ✅ **Comments**: Function headers and complex logic explained
- ✅ **Error Handling**: All critical operations checked
- ✅ **Modular Design**: Functions < 100 lines
- ✅ **No Magic Numbers**: All constants as inputs or named constants

---

## 🚀 Future Enhancement Possibilities

### Potential Additions

1. **Machine Learning Integration**: Train models on historical patterns
2. **Multi-Symbol Management**: Trade basket of correlated pairs
3. **Telegram Notifications**: Send alerts on trades
4. **Web Dashboard**: Real-time monitoring via REST API
5. **Order Flow Analysis**: Volume profile integration
6. **News Filter Integration**: API-based economic calendar
7. **Correlation Filter**: Avoid overexposure
8. **Adaptive Parameters**: Self-optimizing based on market regime

---

## 📚 Code Reference

### Main Functions

| Function | Purpose | Returns |
|----------|---------|---------|
| `OnInit()` | Initialize indicators, validate settings | INIT_SUCCEEDED/FAILED |
| `OnTick()` | Main execution, trade logic | void |
| `UpdateIndicators()` | Copy all indicator buffers | bool |
| `AnalyzeMarket()` | Signal generation | 1=BUY, -1=SELL, 0=NONE |
| `DetectSwingAndUpdateFibonacci()` | Fibonacci calculation | void |
| `OpenBuyTrade()` | Execute buy order | void |
| `OpenSellTrade()` | Execute sell order | void |
| `ManageOpenPositions()` | Breakeven/trailing/exit | void |
| `CalculateLotSize()` | Risk-based position sizing | double |
| `PassSafetyChecks()` | All safety validations | bool |

---

**Last Updated**: 2025-01-15  
**Version**: 1.00  
**Compiler**: MQL5 Build 4360+

---

*This technical documentation is for advanced users and developers who want to understand or modify the EA's internal logic.*
