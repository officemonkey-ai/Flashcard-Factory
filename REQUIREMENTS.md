# Flashcard Factory (v1.0)

A browser-based tool for generating high-precision, double-sided flashcards on A4 paper. Designed for parents and educators to create DIY learning materials with customized sizing, image manipulation, and multilingual text support.

## 1. Core Objectives
* **Format:** Produce two cards per A4 sheet with **customizable dimensions** (defaulting to 4R / 152.4mm x 101.6mm).
* **Alignment:** Ensure perfect front-to-back registration for double-sided printing (Flip on Long Edge).
* **Portability:** Single-file HTML application (no build steps, no backend required).
* **WYSIWYG:** The screen preview must match the PDF output 1:1, specifically regarding image rotation, cropping, and text optical vertical alignment.

## 2. Functional Requirements

### 2.1. Workspace & Layout
- [x] **Canvas:** Represent an A4 sheet visually on screen.
- [x] **Dynamic Grid:** Render two card frames (Top and Bottom).
- [x] **Custom Sizing:** Users can input Width and Height (in cm) to resize the cards dynamically.
- [x] **Modes:** Toggle between "Front" (Image View) and "Back" (Text View).

### 2.2. Front (Image Editing)
- [x] **Input:** Support Drag & Drop for JPG/PNG files.
- [x] **Optimization:** Automatically compress large images to ~3000px width to balance print quality with file size.
- [x] **Manipulation Tools:**
    -   **Smart Fit:** Logic to initially cover the frame without distortion.
    -   **Pan:** Drag to move image within the frame.
    -   **Zoom:** Slider to scale (0.1x to 3x).
    -   **Rotate:** Rotate image left/right in 90-degree increments.
    -   **Clear:** Button to remove the current image and reset the card.
- [x] **Aspect Ratio Integrity:** Images must maintain their natural aspect ratio regardless of the card container's dimensions (requiring overrides of default CSS behavior).

### 2.3. Back (Typography)
- [x] **Input:** Content-editable text area with support for **multi-line text** (preserving newlines/whitespace).
- [x] **Styling:**
    -   Font Family Selection (Noto Sans, Noto Serif, Ma Shan Zheng/Brush).
    -   Font Size Slider (12px - 120px).
- [x] **Alignment & Positioning:**
    -   **Optical Centering:** Automatic calculation to counteract PDF renderer baseline drift (shifting text slightly up based on font size).
    -   **Manual Nudge:** "Up" and "Down" buttons to manually fine-tune vertical text position.
    -   **Relative Positioning:** Text movement must use CSS relative positioning (`top` property) to ensure compatibility with the PDF renderer.
- [x] **Character Support:** Full rendering support for Chinese/Japanese/Unicode characters via Google Fonts.

### 2.4. Persistence (Save/Load)
- [x] **Save:** Export current state to a local JSON file (`.fc` extension). State includes:
    -   Card Content (Text, Images as Base64).
    -   Transforms (Zoom, Pan X/Y, **Rotation**).
    -   Text Settings (Font, Size, **Vertical Offset**).
    -   **Global Dimensions** (Card Width/Height).
- [x] **Load:** Parse `.fc` files and restore application state.
- [x] **Async Loading:** Ensure all images are fully loaded and geometry calculated (`baseScale`) before rendering the UI to prevent "tiny image" bugs.

### 2.5. PDF Generation
- [x] **Library:** Use `jspdf` for document structure and `html2canvas` for rendering.
- [x] **Structure:**
    -   Page 1: Images + Cutting Guides.
    -   Page 2: Text + Cutting Guides.
- [x] **Dynamic Geometry:** Cutting guides and image placement must adapt to the user-defined card dimensions.
- [x] **Rendering Strategy:** Use **"Clone & Patch Strategy"**:
    1.  Clone the DOM node.
    2.  Apply explicit `line-height` and remove ghost newlines.
    3.  Apply relative positioning offsets for text.
    4.  Snapshot to canvas.

## 3. Technical Constraints & Stack
* **Architecture:** Single HTML file containing CSS, JS, and Markup.
* **Dependencies:**
    * Tailwind CSS (CDN) for UI styling.
    * FontAwesome (CDN) for icons.
    * Google Fonts (CDN) for typography.
    * jsPDF (CDN) for PDF generation.
    * html2canvas (CDN) for DOM rasterization.
* **CSS Overrides:** **Critical**: The application must strictly override Tailwind's default `img { max-width: 100% }` reset. Image elements must have `max-width: none` and `max-height: none` to ensure JavaScript-calculated dimensions (based on natural aspect ratio) are respected and not squashed by the card container width.
* **Browser Support:** Modern Browsers (Chrome, Edge, Firefox).

## 4. Test Criteria (QA)

### A. The "Hold to Light" Test
* **Procedure:** Print a sheet double-sided. Hold up to a light source.
* **Pass Criteria:** The borders of the Front image must align with the borders of the Back text box with <1mm deviation, regardless of the custom size selected.

### B. The Multiline & Rotation Test
* **Procedure:** Rotate an image 90 degrees on the front. Type 3 lines of text on the back. Generate PDF.
* **Pass Criteria:** The PDF shows the image rotated correctly (not original orientation) and the text maintains all line breaks.

### C. The Vertical Drift Test (Optical Center)
* **Procedure:** Set a large font size (e.g., 100px). Generate PDF without manual adjustment.
* **Pass Criteria:** The text in the PDF must appear visually centered (centering the "Cap Height"), not shifted downwards by the font descenders or `html2canvas` baseline quirks.

### D. The Persistence Test
* **Procedure:** Load a project, change the card size from 4R to 10cm x 10cm, save, refresh, and load.
* **Pass Criteria:** The app restores the custom 10x10cm dimensions, and images maintain their zoom/pan positions relative to the new frame.

### E. The Aspect Ratio Test
* **Procedure:** Create a card with a wide aspect ratio (e.g., 15cm x 5cm). Upload a square image (1:1 ratio).
* **Pass Criteria:** The image should **not** appear squashed or stretched. It should maintain its 1:1 ratio, filling the card frame based on the "Smart Fit" logic (likely cropping the top/bottom), rather than being forced to fit the 15x5 container exactly.