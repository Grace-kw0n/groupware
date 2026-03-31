export const formatValue = (value) => Intl.NumberFormat('en-US', {
  style: 'currency',
  currency: 'USD',
  maximumSignificantDigits: 3,
  notation: 'compact',
}).format(value);

export const formatThousands = (value) => Intl.NumberFormat('en-US', {
  maximumSignificantDigits: 3,
  notation: 'compact',
}).format(value);

export const getCssVariable = (variable) => {
  return getComputedStyle(document.documentElement).getPropertyValue(variable).trim();
};

const adjustHexOpacity = (hexColor, opacity) => {
  hexColor = hexColor.replace('#', '');
  const r = parseInt(hexColor.substring(0, 2), 16);
  const g = parseInt(hexColor.substring(2, 4), 16);
  const b = parseInt(hexColor.substring(4, 6), 16);
  return `rgba(${r}, ${g}, ${b}, ${opacity})`;
};

const adjustHSLOpacity = (hslColor, opacity) => {
  return hslColor.replace('hsl(', 'hsla(').replace(')', `, ${opacity})`);
};

const adjustOKLCHOpacity = (oklchColor, opacity) => {
  return oklchColor.replace(/oklch\((.*?)\)/, (match, p1) => `oklch(${p1} / ${opacity})`);
};

// 👈 신규 추가: RGB/RGBA 지원 함수
const adjustRGBOpacity = (rgbColor, opacity) => {
  if (rgbColor.startsWith('rgba')) {
    return rgbColor.replace(/[\d.]+\)$/g, `${opacity})`);
  }
  return rgbColor.replace('rgb(', 'rgba(').replace(')', `, ${opacity})`);
};

export const adjustColorOpacity = (color, opacity) => {
  if (!color || typeof color !== 'string') return 'transparent';

  const cleanColor = color.trim();

  // 👈 핵심: throw 대신 try-catch와 기본값 반환으로 방어
  try {
    if (cleanColor.startsWith('#')) {
      return adjustHexOpacity(cleanColor, opacity);
    } else if (cleanColor.startsWith('hsl')) {
      return adjustHSLOpacity(cleanColor, opacity);
    } else if (cleanColor.startsWith('oklch')) {
      return adjustOKLCHOpacity(cleanColor, opacity);
    } else if (cleanColor.startsWith('rgb')) {
      return adjustRGBOpacity(cleanColor, opacity);
    } else {
      // 모르는 형식이면 에러를 내지 않고 원본을 반환 (차트 멈춤 방지)
      return cleanColor;
    }
  } catch (e) {
    return cleanColor;
  }
};

export const oklchToRGBA = (oklchColor) => {
  try {
    const tempDiv = document.createElement('div');
    tempDiv.style.color = oklchColor;
    document.body.appendChild(tempDiv);
    const computedColor = window.getComputedStyle(tempDiv).color;
    document.body.removeChild(tempDiv);
    return computedColor;
  } catch (e) {
    return oklchColor;
  }
};