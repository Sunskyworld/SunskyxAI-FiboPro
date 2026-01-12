# 📘 SunskyxAI FiboPro - Complete Documentation

## 🎯 Overview

**SunskyxAI FiboPro** is a professional-grade, intelligent multi-asset trading Expert Advisor for MetaTrader 5. It combines advanced technical analysis, Fibonacci intelligence, price action recognition, and sophisticated risk management to identify high-probability trade setups.

### Key Features

✅ **Multi-Asset Support**: Works on Forex, Cryptocurrencies, Indices, Commodities, Metals, Energy markets, and Synthetic instruments

✅ **Advanced Technical Analysis**: Multiple indicator confirmation (MA, RSI, MACD, Stochastic, ATR)

✅ **Fibonacci Intelligence**: Automatic swing detection and Fibonacci level calculation

✅ **Price Action Recognition**: Detects candlestick patterns (Engulfing, Hammer, Shooting Star)

✅ **Divergence Detection**: RSI-based bullish and bearish divergence identification

✅ **Professional Risk Management**: Risk-based position sizing with ATR-based stops

✅ **Trade Management**: Automatic breakeven and trailing stop functionality

✅ **Safety Filters**: Daily loss limits, spread filters, time/day filters

✅ **Comprehensive Logging**: CSV trade logs with full transparency

✅ **Non-Repainting Logic**: All signals are confirmed and reliable

---

## 📦 Installation

### Step 1: Download the EA File
- Download `SunskyxAI_FiboPro.mq5` from this repository

### Step 2: Install in MT5
1. Open MetaTrader 5
2. Click **File → Open Data Folder**
3. Navigate to **MQL5 → Experts**
4. Copy `SunskyxAI_FiboPro.mq5` into this folder
5. Restart MetaTrader 5 or click **Refresh** in the Navigator

### Step 3: Compile (Optional)
1. Open **MetaEditor** (F4 in MT5)
2. Open the `SunskyxAI_FiboPro.mq5` file
3. Click **Compile** (F7)
4. Verify: **0 errors, 0 warnings**

### Step 4: Attach to Chart
1. Open a chart of your desired instrument
2. Navigate to **Navigator → Expert Advisors**
3. Drag `SunskyxAI_FiboPro` onto the chart
4. Configure settings (see Configuration section)
5. Enable **AutoTrading** (top toolbar button)

---

## ⚙️ Configuration Guide

### 🎯 Risk & Money Management

| Parameter | Default | Description |
|-----------|---------|-------------|
| `RiskPercent` | 2.0 | Risk per trade as % of account balance |
| `UseEquityForRisk` | false | Use equity instead of balance for risk calculation |
| `MinLotSize` | 0.01 | Minimum position size |
| `MaxLotSize` | 10.0 | Maximum position size |
| `RiskRewardRatio` | 2.0 | Minimum risk-to-reward ratio (1:2 means 2x profit vs risk) |

**Recommendations:**
- Conservative: `RiskPercent = 1.0`, `RiskRewardRatio = 2.5`
- Moderate: `RiskPercent = 2.0`, `RiskRewardRatio = 2.0`
- Aggressive: `RiskPercent = 3.0`, `RiskRewardRatio = 1.5`

---

### 📈 Trend Indicators

| Parameter | Default | Description |
|-----------|---------|-------------|
| `FastMA_Period` | 20 | Fast moving average period |
| `SlowMA_Period` | 50 | Slow moving average period |
| `LongTermMA_Period` | 200 | Long-term trend filter period |
| `MA_Method` | EMA | Moving average type (SMA/EMA/SMMA/LWMA) |
| `MA_Price` | CLOSE | Price to apply MA to |
| `UseHigherTFConfirmation` | false | Enable higher timeframe trend confirmation |
| `HigherTF` | H4 | Higher timeframe for confirmation |

**Recommendations:**
- For scalping: Fast=10, Slow=20, LongTerm=100
- For day trading: Fast=20, Slow=50, LongTerm=200 (default)
- For swing trading: Fast=50, Slow=100, LongTerm=200

---

### 📊 Momentum Indicators

#### RSI Settings
| Parameter | Default | Description |
|-----------|---------|-------------|
| `RSI_Period` | 14 | RSI calculation period |
| `RSI_Oversold` | 30.0 | Oversold threshold |
| `RSI_Overbought` | 70.0 | Overbought threshold |

#### MACD Settings
| Parameter | Default | Description |
|-----------|---------|-------------|
| `MACD_Fast` | 12 | Fast EMA period |
| `MACD_Slow` | 26 | Slow EMA period |
| `MACD_Signal` | 9 | Signal line period |

#### Stochastic Settings
| Parameter | Default | Description |
|-----------|---------|-------------|
| `Stoch_K` | 5 | %K period |
| `Stoch_D` | 3 | %D period |
| `Stoch_Slowing` | 3 | Slowing parameter |
| `Stoch_Oversold` | 20.0 | Oversold level |
| `Stoch_Overbought` | 80.0 | Overbought level |

---

### 💹 Volatility (ATR)

| Parameter | Default | Description |
|-----------|---------|-------------|
| `ATR_Period` | 14 | ATR calculation period |
| `ATR_Multiplier_SL` | 2.0 | Multiplier for ATR-based stop loss |
| `MinATR_Filter` | 0.0 | Minimum ATR to allow trades (0 = disabled) |

**Purpose**: ATR is used for:
- Dynamic stop loss placement
- Volatility filtering (avoid low-volatility periods)
- Position sizing adjustment

---

### 🎯 Fibonacci Settings

| Parameter | Default | Description |
|-----------|---------|-------------|
| `UseFibonacci` | true | Enable Fibonacci analysis |
| `FiboSwingBars` | 10 | Bars to look back for swing detection |
| `FiboEntryMin` | 38.2 | Minimum Fibonacci retracement for entry |
| `FiboEntryMax` | 61.8 | Maximum Fibonacci retracement for entry |
| `UseFiboSL` | true | Use Fibonacci-based stop loss |
| `UseFiboTP` | true | Use Fibonacci extension for take profit |
| `FiboTPLevel` | 161.8 | Fibonacci extension target |
| `DrawFibonacci` | true | Draw Fibonacci levels on chart |

**How it Works:**
1. EA automatically detects swing highs and lows
2. Draws Fibonacci retracement levels
3. Waits for price to enter the "golden zone" (38.2% - 61.8%)
4. Takes trades when other conditions align
5. Sets TP at Fibonacci extension (161.8%)

---

### 📉 Price Action Settings

| Parameter | Default | Description |
|-----------|---------|-------------|
| `UseBreakout` | true | Enable breakout detection |
| `BreakoutBars` | 20 | Period for breakout calculation |
| `UseCandlePatterns` | true | Enable candlestick pattern detection |
| `MinCandleRange` | 0.0 | Minimum candle size (0=auto) |
| `RequireStrongMomentum` | true | Require momentum confirmation |

**Detected Patterns:**
- ✅ Bullish Engulfing
- ✅ Bearish Engulfing
- ✅ Hammer
- ✅ Shooting Star
- ✅ Strong momentum candles

---

### 🔍 Divergence Detection

| Parameter | Default | Description |
|-----------|---------|-------------|
| `UseDivergence` | true | Enable RSI divergence detection |
| `DivergenceLookback` | 50 | Bars to scan for divergence |

**How it Works:**
- **Bullish Divergence**: Price makes lower low, RSI makes higher low → potential reversal up
- **Bearish Divergence**: Price makes higher high, RSI makes lower high → potential reversal down

---

### 🛡️ Trade Management

| Parameter | Default | Description |
|-----------|---------|-------------|
| `UseBreakeven` | true | Enable breakeven functionality |
| `BreakevenPips` | 20.0 | Pips profit to trigger breakeven |
| `BreakevenOffset` | 5.0 | Offset from entry (in pips) |
| `UseTrailing` | true | Enable trailing stop |
| `TrailingStart` | 30.0 | Pips profit to start trailing |
| `TrailingStop` | 20.0 | Trailing stop distance |
| `TrailingStep` | 10.0 | Step size for trailing updates |
| `UseParabolicExit` | false | Use Parabolic SAR for exits |
| `SAR_Step` | 0.02 | Parabolic SAR step |
| `SAR_Maximum` | 0.2 | Parabolic SAR maximum |

**Example:**
- Trade opens at 1.1000
- Price moves to 1.1020 (+20 pips) → SL moves to 1.1005 (breakeven + 5 pip offset)
- Price moves to 1.1030 (+30 pips) → Trailing activates, SL at 1.1010
- Price moves to 1.1050 → SL trails to 1.1030

---

### 🛡️ Safety & Filters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `MaxOpenTrades` | 3 | Maximum simultaneous positions |
| `MaxDailyLoss` | 5.0 | Maximum daily loss (% of balance) |
| `MinEquity` | 100.0 | Minimum account equity to trade |
| `MaxSpreadPips` | 3.0 | Maximum allowed spread |
| `UseTimeFilter` | false | Enable trading hours filter |
| `StartHour` | 0 | Trading start hour (0-23) |
| `EndHour` | 23 | Trading end hour (0-23) |
| `TradeMon` | true | Trade on Monday |
| `TradeTue` | true | Trade on Tuesday |
| `TradeWed` | true | Trade on Wednesday |
| `TradeThu` | true | Trade on Thursday |
| `TradeFri` | true | Trade on Friday |

**Safety Features:**
- ✅ Automatic daily loss protection
- ✅ Spread spike protection
- ✅ Time-of-day filtering (avoid news, illiquid hours)
- ✅ Maximum position limit
- ✅ Minimum equity requirement

---

### 🔧 General Settings

| Parameter | Default | Description |
|-----------|---------|-------------|
| `MagicNumber` | 777888 | Unique identifier for this EA |
| `TradeComment` | SunskyxAI_FiboPro | Comment on all trades |
| `Slippage` | 10 | Maximum slippage in points |
| `EnableLogging` | true | Enable CSV trade logging |

---

## 📊 Signal Scoring System

The EA uses a **weighted scoring system** to identify high-probability trades. Each condition adds points:

### BUY Signal Components
| Condition | Score |
|-----------|-------|
| Fast MA > Slow MA | +1 |
| Price > Long-term MA | +1 |
| Higher TF uptrend | +1 |
| RSI oversold recovery | +2 |
| MACD bullish cross | +1 |
| Stochastic oversold | +1 |
| Bullish candle | +1 |
| Bullish engulfing/hammer | +2 |
| Breakout upward | +2 |
| Bullish RSI divergence | +2 |
| Price in Fibo buy zone | +2 |

**Minimum Score Required**: 5 points (adjustable in code)

### SELL Signal Components
Same scoring logic applies in reverse for sell signals.

---

## 🎯 Trading Strategy Logic

### Entry Conditions (BUY Example)

The EA requires **multiple confirmations** before entering:

1. **Trend Confirmation**
   - Fast MA > Slow MA (short-term uptrend)
   - Price > 200 MA (long-term uptrend)
   - Optional: Higher timeframe uptrend

2. **Momentum Confirmation**
   - RSI recovering from oversold OR
   - MACD bullish crossover OR
   - Stochastic in oversold zone

3. **Structure Confirmation**
   - Price in Fibonacci golden zone (38.2-61.8%) OR
   - Breakout above recent highs OR
   - Bullish divergence detected

4. **Price Action Confirmation**
   - Bullish candle pattern OR
   - Strong momentum candle

5. **Safety Checks**
   - Spread < max allowed
   - ATR > minimum (if set)
   - Within trading hours
   - Below max open trades

### Exit Conditions

The EA exits trades using:

1. **Take Profit**: Fibonacci extension or risk:reward based
2. **Stop Loss**: ATR-based or Fibonacci-based
3. **Breakeven**: Automatically after X pips profit
4. **Trailing Stop**: Dynamic stop that follows price
5. **Parabolic SAR**: Optional trend reversal exit
6. **Daily Loss Limit**: Emergency stop if max loss reached

---

## 📈 Performance Optimization

### For Different Markets

#### Forex Majors (EURUSD, GBPUSD, etc.)
```
RiskPercent = 2.0
ATR_Period = 14
FastMA_Period = 20
SlowMA_Period = 50
MaxSpreadPips = 2.0
```

#### Forex Exotics
```
RiskPercent = 1.5
MaxSpreadPips = 5.0
MinATR_Filter = higher value
```

#### Cryptocurrencies (BTC, ETH)
```
RiskPercent = 1.0 - 2.0
ATR_Multiplier_SL = 3.0
MaxSpreadPips = 10.0
RiskRewardRatio = 3.0
```

#### Indices (US30, NAS100, SPX500)
```
RiskPercent = 2.0
FastMA_Period = 10
SlowMA_Period = 20
UseHigherTFConfirmation = true
```

#### Commodities (Gold, Oil)
```
RiskPercent = 1.5
ATR_Multiplier_SL = 2.5
MaxSpreadPips = 5.0
UseTimeFilter = true (avoid rollover)
```

### Timeframe Recommendations

| Timeframe | Strategy Type | Settings |
|-----------|--------------|----------|
| M5 - M15 | Scalping | Fast=10, Slow=20, BreakevenPips=10 |
| M15 - H1 | Intraday | Fast=20, Slow=50, BreakevenPips=20 |
| H1 - H4 | Swing | Fast=30, Slow=60, BreakevenPips=30 |
| H4 - D1 | Position | Fast=50, Slow=100, BreakevenPips=50 |

---

## 🧪 Backtesting Guide

### Step 1: Open Strategy Tester
1. Press **Ctrl + R** in MT5
2. Select **SunskyxAI_FiboPro**

### Step 2: Configure Test
- **Symbol**: Choose your instrument
- **Period**: H1 or H4 recommended
- **Date Range**: Minimum 6-12 months
- **Optimization**: Start with default settings

### Step 3: Analyze Results
Look for:
- ✅ **Win Rate**: Target 60-70%+
- ✅ **Profit Factor**: > 1.5
- ✅ **Sharpe Ratio**: > 1.0
- ✅ **Max Drawdown**: < 20%
- ✅ **Recovery Factor**: > 3.0

### Step 4: Optimization
Optimize these parameters:
1. `FastMA_Period` (10-30)
2. `SlowMA_Period` (30-70)
3. `RSI_Period` (10-20)
4. `ATR_Multiplier_SL` (1.5-3.0)
5. `RiskRewardRatio` (1.5-3.0)

**Warning**: Don't over-optimize! Test on out-of-sample data.

---

## 📁 Trade Logging

When `EnableLogging = true`, the EA creates CSV files in the **Common folder**:

**File Location**: 
- Windows: `C:\Users\[YourName]\AppData\Roaming\MetaQuotes\Terminal\Common\Files\`
- Mac: `~/Library/Application Support/MetaQuotes/Terminal/Common/Files/`

**File Format**: `SunskyxAI_FiboPro_[SYMBOL]_[DATE].csv`

**Columns**:
- Timestamp
- Action (OPEN/CLOSE)
- Symbol
- Type (BUY/SELL)
- Lots
- Price
- Stop Loss
- Take Profit
- Profit
- Balance
- Comment

---

## 🛠️ Troubleshooting

### EA Not Opening Trades

**Check:**
1. ✅ AutoTrading enabled (button in toolbar)
2. ✅ EA smiley face in top-right corner (not sad face)
3. ✅ Spread not too high
4. ✅ Check Experts tab for log messages
5. ✅ Ensure sufficient account balance
6. ✅ Check if time/day filters are blocking

### Trades Closing Immediately

**Possible Causes:**
- Stop loss too tight (increase `ATR_Multiplier_SL`)
- Spread spike
- Parabolic SAR exit triggered immediately

### No Fibonacci Lines on Chart

**Solution:**
- Set `DrawFibonacci = true`
- Ensure sufficient historical data
- Check if swings are being detected (see logs)

### Compilation Errors

**Common Fixes:**
- Ensure MT5 is updated to latest version
- Check that `Trade.mqh` library exists
- Verify syntax carefully (MQL5 is case-sensitive)

---

## ⚠️ Risk Disclaimer

**IMPORTANT**: Trading involves substantial risk of loss. This Expert Advisor is provided for educational purposes.

- ✅ Always test on demo account first
- ✅ Never risk more than you can afford to lose
- ✅ Past performance does not guarantee future results
- ✅ Use proper risk management (1-2% per trade)
- ✅ Monitor your account regularly
- ✅ Be aware of broker execution quality

---

## 📞 Support & Updates

### Customization Requests
This EA can be customized for:
- Specific instruments
- Additional indicators
- Alternative entry/exit logic
- Multi-symbol trading
- Telegram notifications
- Web dashboard integration

### Version History
- **v1.00**: Initial release with full feature set

---

## 🎓 Learning Resources

### Recommended Reading
1. **Technical Analysis**: Learn about MA, RSI, MACD, Fibonacci
2. **Risk Management**: Position sizing, stop loss strategies
3. **Price Action**: Candlestick patterns, support/resistance
4. **Backtesting**: How to properly test and optimize EAs

### MT5 Resources
- [MQL5 Documentation](https://www.mql5.com/en/docs)
- [MQL5 Forum](https://www.mql5.com/en/forum)
- [MT5 User Guide](https://www.metatrader5.com/en/terminal/help)

---

## ✨ Summary

**SunskyxAI FiboPro** is a comprehensive trading solution that combines:

✅ **Intelligence**: Multi-indicator analysis with scoring system
✅ **Precision**: Fibonacci-based entry/exit zones
✅ **Safety**: Robust risk management and filters
✅ **Flexibility**: Works on all instruments and timeframes
✅ **Transparency**: Full logging and visualization
✅ **Automation**: Set it and forget it (with monitoring)

**Target Performance**: 70%+ win rate with 1:2+ risk:reward ratio

**Best Used**: On trending and range-bound markets with clear structure

---

## 📄 License

This Expert Advisor is proprietary software. All rights reserved.

Unauthorized distribution, modification, or commercial use is prohibited without explicit permission.

---

**Happy Trading! 🚀📈**

*Remember: The best EA is one combined with human oversight and sound trading principles.*
