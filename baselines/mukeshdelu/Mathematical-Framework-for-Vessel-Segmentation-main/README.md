# A Mathematical Framework for Retinal Vessel Segmentation: Fractional Hessian-Based Curvature Analysis

This repository provides a MATLAB implementation of a retinal blood vessel segmentation method based on **Fractional Hessian filtering** and **Adaptive Principal Curvature (APC)** analysis.  
This approach enhances thin and low-contrast retinal vessels, making it suitable for assessing diabetic retinopathy and glaucoma.

---

## ✨ Features
- Fractional-order directional gradient and Hessian computation
- Adaptive principal curvature enhancement
- CLAHE-based contrast improvement
- Automatic ISODATA thresholding with option for manual threshold
- Very small and easy-to-understand MATLAB codebase

---

## 📂 Repository Structure
```
Mathematical-Framework-for-Vessel-Segmentation/
├─ src/
│ ├─ run_demo.m # Main script (execute this)
│ ├─ preprocessImage.m # Pre-processing (mask + smoothing)
│ ├─ bvd.m # Fractional Hessian + APC computation
│ └─ postprocessVessel.m # CLAHE + threshold + small segment removal
├─ examples/
│ └─ DRIVE_Dataset_Image_39_training.tif # Example test image
│ └─ result.png # Result on the test image
├─ README.md
├─ LICENSE
```
  
