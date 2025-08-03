# Jilei-hu-matlabcode
Source code for "A new predictive modeling of accumulation landslide displacements considering its internal factors based on Bayesian vector autoregressive method", submitted to Computers and Geosciences
# Bayesian VAR Landslide Prediction Code

## Manuscript Information
**Title**: A new predictive modeling of accumulation landslide displacements considering its internal factors based on Bayesian vector autoregressive method  
**Status**: Submitted to *Computers and Geosciences*  
**Code DOI**: Will be assigned upon acceptance  

## Core Functions
### 1. Signal Decomposition (`ZD3_EEMD.m`)
- **Algorithm**: Ensemble Empirical Mode Decomposition (EEMD)  
- **Parameters**:  
  - Noise amplitude = 0.2  
  - Ensemble trials = 100  
- **Outputs**:  
  - `trend.mat`: Long-term displacement trend  
  - `imfs.mat`: Intrinsic Mode Functions  

### 2. Prediction Model (`ZD3_GRU.m`)
- **Algorithm**: Gated Recurrent Unit (GRU)  
- **Output**: `predictions.csv`  

## Input Data Format
```csv
Time,Cumulative_Displacement(mm),Rainfall(mm),Groundwater_Level(m)
2020-01-01,12.5,15.2,3.8
2020-01-02,12.8,0.0,3.7
2020-01-03,13.2,5.1,3.9
