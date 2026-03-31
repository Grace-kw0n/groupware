<?php

namespace App\Exports;

use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\Exportable;
use Maatwebsite\Excel\Concerns\WithHeadings;
use Maatwebsite\Excel\Concerns\WithMapping;

class UniversalExport implements FromCollection, WithHeadings, WithMapping
{
    use Exportable;

    protected $query;
    protected $headings;
    protected $mapCallback;

    public function __construct($query, array $headings = [], callable $mapCallback = null)
    {
        $this->query = $query;
        $this->headings = $headings;
        $this->mapCallback = $mapCallback;
    }

    public function collection()
    {
        return $this->query; // 전달받은 Collection 반환
    }

    public function headings(): array
    {
        return $this->headings;
    }

    public function map($row): array
    {
        if ($this->mapCallback) {
            return call_user_func($this->mapCallback, $row);
        }
        return $row->toArray();
    }
}
