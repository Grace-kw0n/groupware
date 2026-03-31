<?php

namespace App\Services;

use Spatie\LaravelPdf\Facades\Pdf;

class PdfService
{
    /**
     * Browsershot 공통 옵션을 적용한 PDF 인스턴스를 반환
     */
    protected function getPdfInstance($view, $data)
    {
        return Pdf::view($view, $data)
            ->withBrowsershot(function ($bs) {
                $bs->noSandbox()
                    ->emulateMedia('screen')
                    ->setDelay(200) // 0.2초 대기 (가벼운 CSS로 변경 시 충분함)
                    ->addChromiumArguments([
                        'disable-gpu',                // 하드웨어 가속 끄기
                        'disable-dev-shm-usage',      // 공유 메모리 에러 방지
                        'disable-extensions',         // 확장 프로그램 금지
                        'no-first-run',              // 첫 실행 알림 건너뛰기
                        'disable-setuid-sandbox',     // 권한 충돌 방지
                    ]);
            })
            ->format('a4');
    }

    /**
     * 1. 범용 테이블 형식의 PDF 다운로드
     *
     * @param string $filename 파일명 (날짜가 자동으로 붙음)
     * @param string $title 문서 제목
     * @param array $headers 테이블 헤더
     * @param array $data 2차원 데이터 배열
     */
    public function downloadTable(string $filename, string $title, array $headers, array $data)
    {
        return $this->getPdfInstance('pdf.universal-table', [
            'title' => $title,
            'headers' => $headers,
            'data' => $data
        ])
            ->download($filename . '_' . date('Ymd_Hi') . '.pdf');
    }

    /**
     * 2. 사용자 정의 뷰를 사용한 PDF 다운로드
     *
     * @param string $filename 파일명
     * @param string $view 블레이드 뷰 경로
     * @param array $data 전달할 데이터
     */
    public function downloadCustom(string $filename, string $view, array $data)
    {
        return $this->getPdfInstance($view, $data)
            ->download($filename . '_' . date('Ymd_Hi') . '.pdf');
    }
}
