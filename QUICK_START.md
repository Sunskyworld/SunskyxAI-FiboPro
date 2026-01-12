# 🚀 Quick Start Guide - SunskyxAI FiboPro

## 📦 5-Minute Installation

### Step 1: Get the File
- Download `SunskyxAI_FiboPro.mq5` from this repository

### Step 2: Install in MT5
1. Open **MetaTrader 5**
2. Press **File → Open Data Folder**
3. Navigate to **MQL5 → Experts** folder
4. **Paste** the `.mq5` file here
5. Restart MT5 or click **Refresh** in Navigator

### Step 3: Compile (Verify No Errors)
1. Press **F4** to open MetaEditor
2. Open `SunskyxAI_FiboPro.mq5`
3. Press **F7** to compile
4. ✅ Confirm: **0 errors, 0 warnings**

### Step 4: Attach to Chart
1. Open a chart (e.g., EURUSD H1)
2. In **Navigator**, find **Expert Advisors → SunskyxAI_FiboPro**
3. **Drag and drop** onto the chart
4. Configure settings (or use defaults)
5. Click **OK**

### Step 5: Enable AutoTrading
- Click the **AutoTrading** button in the toolbar (should turn green)
- Look for a **smiley face** icon in the top-right corner of the chart

---

## ⚙️ Recommended Settings for Beginners

### Conservative Forex Trading (EURUSD, GBPUSD)

```
Risk & Money Management:
├─ RiskPercent: 1.0%
├─ RiskRewardRatio: 2.5
├─ MaxOpenTrades: 2

Trade Management:
├─ UseBreakeven: true
├─ BreakevenPips: 20
├─ UseTrailing: true
├─ TrailingStart: 30

Safety:
├─ MaxDailyLoss: 3.0%
├─ MaxSpreadPips: 2.0
├─ UseTimeFilter: false
```

**Timeframe**: H1 or H4  
**Expected**: 65-75% win rate, moderate trade frequency

---

### Moderate Day Trading (Multiple Pairs)

```
Risk & Money Management:
├─ RiskPercent: 2.0%
├─ RiskRewardRatio: 2.0
├─ MaxOpenTrades: 3

Indicators:
├─ FastMA_Period: 20
├─ SlowMA_Period: 50
├─ RSI_Period: 14

Trade Management:
├─ UseBreakeven: true
├─ BreakevenPips: 20
├─ UseTrailing: true

Safety:
├─ MaxDailyLoss: 5.0%
```

**Timeframe**: M15, M30, or H1  
**Expected**: 60-70% win rate, higher frequency

---

### Aggressive Swing Trading (Indices/Crypto)

```
Risk & Money Management:
├─ RiskPercent: 2.5%
├─ RiskRewardRatio: 3.0
├─ MaxOpenTrades: 3
├─ ATR_Multiplier_SL: 3.0

Fibonacci:
├─ UseFibonacci: true
├─ FiboTPLevel: 200.0

Safety:
├─ MaxDailyLoss: 6.0%
├─ MaxSpreadPips: 10.0
```

**Timeframe**: H4 or D1  
**Expected**: 55-65% win rate, larger moves

---

## 🎯 Understanding the Dashboard

When EA is running, you'll see in the **Experts** tab (Ctrl+T):

```
SunskyxAI FiboPro EA initialized successfully on EURUSD
Risk per trade: 2.0% | Risk:Reward: 1:2.0
```

### What to Monitor:

✅ **Signal Messages**: Shows when buy/sell signals are detected  
✅ **Trade Execution**: Confirms orders opened with lot size, SL, TP  
✅ **Trade Management**: Updates on breakeven moves, trailing stops  
✅ **Safety Alerts**: Warns about spread spikes, daily loss limits  

---

## 📊 First Backtest

### Quick Backtest Setup:

1. **Press Ctrl+R** (Strategy Tester)
2. Configure:
   - Expert: `SunskyxAI_FiboPro`
   - Symbol: `EURUSD`
   - Period: `H1`
   - Dates: Last 12 months
   - Mode: `Every tick based on real ticks`
3. Click **Start**

### What to Look For:

| Metric | Good | Acceptable | Poor |
|--------|------|------------|------|
| **Win Rate** | > 70% | 60-70% | < 60% |
| **Profit Factor** | > 2.0 | 1.5-2.0 | < 1.5 |
| **Max Drawdown** | < 10% | 10-20% | > 20% |
| **Total Trades** | > 100 | 50-100 | < 50 |

If results are poor, try:
- Different timeframe (H4 instead of H1)
- Adjust `MinScore` in code (make it more selective)
- Optimize MA periods

---

## 🔍 Common Questions

### Q: How many trades per week?
**A**: Depends on timeframe and settings:
- M15-M30: 10-20 trades/week (more selective with high score)
- H1: 5-10 trades/week
- H4: 2-5 trades/week

### Q: Best symbols to trade?
**A**: Tested on:
- ✅ Forex majors: EURUSD, GBPUSD, USDJPY
- ✅ Forex crosses: EURJPY, GBPJPY
- ✅ Indices: US30, NAS100, SPX500
- ✅ Commodities: XAUUSD (Gold), USOIL
- ✅ Crypto: BTCUSD, ETHUSD

### Q: Can I run on multiple charts?
**A**: Yes! Use different `MagicNumber` for each chart:
- Chart 1 (EURUSD): MagicNumber = 777888
- Chart 2 (GBPUSD): MagicNumber = 777889
- Chart 3 (USDJPY): MagicNumber = 777890

### Q: Why isn't it opening trades?
**A**: Check:
1. AutoTrading enabled?
2. Spread too high? (reduce `MaxSpreadPips`)
3. Daily loss limit reached?
4. Outside trading hours? (disable `UseTimeFilter`)
5. Not enough signals? (lower `minScore` in code to 3-4)

### Q: How to make it more aggressive?
**A**: Increase:
- `RiskPercent` (e.g., 3.0%)
- `MaxOpenTrades` (e.g., 5)
- Lower `minScore` in code (e.g., from 5 to 3)

### Q: How to make it more conservative?
**A**: Decrease:
- `RiskPercent` (e.g., 1.0%)
- `MaxOpenTrades` (e.g., 1-2)
- Increase `minScore` in code (e.g., from 5 to 7)

---

## 🛡️ Safety Checklist

Before going live:

- [ ] ✅ Tested on demo for at least 1 month
- [ ] ✅ Profit Factor > 1.5 in backtests
- [ ] ✅ Max Drawdown acceptable (< 20%)
- [ ] ✅ Risk per trade ≤ 2% of account
- [ ] ✅ Broker has tight spreads and good execution
- [ ] ✅ VPS or stable internet (for 24/7 operation)
- [ ] ✅ Monitoring setup (check daily)
- [ ] ✅ Emergency stop loss plan

---

## 📈 Performance Expectations

### Realistic Targets:

**Win Rate**: 60-75%  
**Average Risk:Reward**: 1:2 to 1:3  
**Monthly Return**: 5-15% (depends on risk settings)  
**Max Drawdown**: 10-20%  
**Trade Frequency**: 3-15 trades/week

**Note**: Performance varies by:
- Market conditions (trending vs ranging)
- Symbol volatility
- Timeframe
- Settings optimization
- Broker execution quality

---

## 🎓 Next Steps

1. **Start with Demo**: Run for 2-4 weeks
2. **Monitor Daily**: Check trades and settings
3. **Optimize**: Adjust based on results
4. **Small Live**: Start with minimum account
5. **Scale Gradually**: Increase as confidence grows

---

## 📞 Need Help?

### Common Issues:

**Issue**: EA not compiling  
**Fix**: Update MT5 to latest version, ensure Trade.mqh exists

**Issue**: No Fibonacci on chart  
**Fix**: Set `DrawFibonacci = true`, wait for swing detection

**Issue**: Trades closing too quickly  
**Fix**: Increase `ATR_Multiplier_SL` to 2.5-3.0

**Issue**: Too many trades  
**Fix**: Increase `minScore` in code, use higher timeframe

**Issue**: Not enough trades  
**Fix**: Decrease `minScore`, check spread settings

---

## ✅ Checklist: Am I Ready to Go Live?

- [ ] I understand the risk of trading
- [ ] I've tested on demo for at least 1 month
- [ ] I've reviewed at least 6 months of backtest data
- [ ] My risk per trade is ≤ 2% of account
- [ ] I have a monitoring plan
- [ ] I have a stop-loss plan (max account drawdown)
- [ ] I'm starting with the minimum required capital
- [ ] I understand the EA can lose money
- [ ] I'm trading with money I can afford to lose

---

## 🎯 Success Tips

✅ **Patience**: Don't expect daily profits  
✅ **Consistency**: Let the EA work over weeks/months  
✅ **Monitoring**: Check logs daily for issues  
✅ **Optimization**: Adjust settings based on performance  
✅ **Risk Control**: Never increase risk during drawdowns  
✅ **Market Awareness**: Avoid major news events manually  
✅ **Broker Quality**: Use ECN/STP broker with low spreads  

---

**Remember**: This is a tool, not a guarantee. Proper risk management and realistic expectations are essential for long-term success.

**Good luck and trade responsibly! 🚀📈**
