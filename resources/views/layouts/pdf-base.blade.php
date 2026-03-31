<!DOCTYPE html>
<html lang="ko">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>@yield('title', 'Document')</title>

    <!-- 1. 핵심: 무거운 JS 대신 가벼운 정적 CSS만 사용 -->
    <link href="https://cdn.jsdelivr.net/npm/tailwindcss@2.2.19/dist/tailwind.min.css" rel="stylesheet">
    <!-- Tailwind 3 기능을 위한 Typography 플러그인 등은 필요한 경우에만 추가 -->
    <link href="https://unpkg.com/@tailwindcss/typography@0.5.0/dist/typography.min.css" rel="stylesheet">

    <!-- 2. SunEditor 본문 스타일 로드 -->
    <link href="https://cdn.jsdelivr.net/npm/suneditor@latest/dist/css/suneditor.min.css" rel="stylesheet">

    <style>
        body {
            /* 한글 폰트 및 배경색 보존 옵션 */
            font-family: 'Malgun Gothic', '맑은 고딕', 'NanumGothic', sans-serif;
            -webkit-print-color-adjust: exact;
            print-color-adjust: exact;
        }

        @page {
            margin: 10mm;
        }
    </style>
    @stack('styles')
</head>

<body class="bg-gray-50 font-sans antialiased text-gray-900 @yield('body-class', 'p-8')">

    <div class="max-w-4xl mx-auto">
        @yield('content')
    </div>

</body>

</html>