<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

use App\Traits\Searchable;
use App\Traits\Filterable;
use App\Traits\HasAttachments;

class Article extends Model
{
    use HasFactory, Searchable, Filterable, HasAttachments;

    public const PER_PAGE = 10;

    public $searchable = ['title', 'body', 'attachments'];
    public $allowedSorts = ['title', 'created_at', 'user_id'];

    protected $fillable = [
        'title',
        'body',
        'user_id',
        'attachments',
    ];

    /**
     * 게시글을 작성한 사용자 정보를 가져옵니다.
     */
    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
