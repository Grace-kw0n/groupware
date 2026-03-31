<?php

namespace App\Http\Controllers;

use App\Models\Article;
use Illuminate\Http\Request;
use App\Exports\UniversalExport;
use Spatie\LaravelPdf\Facades\Pdf;
use Maatwebsite\Excel\Facades\Excel;
use App\Services\FileService;

class ArticleController extends Controller
{
    public function index(Request $request)
    {
        $articles = Article::applyFilters($request, false, ['user'])
            ->paginate(Article::PER_PAGE)
            ->withQueryString();

        return view('pages.articles.index', [
            'articles' => $articles,
            'search' => $request->search,
            'searchType' => $request->search_type ?? 'all',
            'sort' => $request->input('sort', 'created_at'),
            'direction' => $request->input('direction', 'desc')
        ]);
    }


    public function create()
    {
        return view('pages/articles/create');
    }

    public function store(Request $request, FileService $fileService)
    {
        $request->validate([
            'title' => 'required|string|max:255',
            'body' => 'required|string',
            'attachments.*' => 'nullable|file|max:10240', // 각 파일 최대 10MB
        ]);

        $article = Article::create([
            'title' => $request->input('title'),
            'body' => $request->input('body'),
            'user_id' => auth()->id()
        ]);

        if ($request->hasFile('attachments')) {
            $filesData = $fileService->storeMultiple($request->file('attachments'));
            $article->addAttachments($filesData);
        }

        return redirect()->route('articles')->with('success', '성공적으로 등록되었습니다.');
    }

    public function show($id)
    {
        $article = Article::findOrFail($id);
        return view('pages.articles.show', compact('article'));
    }

    public function edit($id)
    {
        $article = Article::findOrFail($id);
        $this->authorize('update', $article);
        return view('pages.articles.edit', compact('article'));
    }

    public function update(Request $request, $id, FileService $fileService)
    {
        $request->validate([
            'title' => 'required|string|max:255',
            'body' => 'required|string',
            'attachments.*' => 'nullable|file|max:10240',
        ]);

        $article = Article::findOrFail($id);

        $this->authorize('update', $article);

        // 삭제 요청된 파일 처리
        if ($request->has('remove_attachments')) {
            foreach ($request->remove_attachments as $path) {
                $fileService->delete($path);
                $article->removeAttachment($path);
            }
        }

        $article->update([
            'title' => $request->input('title'),
            'body' => $request->input('body'),
        ]);

        if ($request->hasFile('attachments')) {
            $filesData = $fileService->storeMultiple($request->file('attachments'));
            $article->addAttachments($filesData);
        }

        return redirect()->route('articles')->with('success', '성공적으로 수정되었습니다.');
    }

    public function destroy($id, FileService $fileService)
    {
        $article = Article::findOrFail($id);
        $this->authorize('delete', $article);

        // 물리적 파일 삭제
        if ($article->attachments) {
            foreach ($article->attachments as $attachment) {
                if (isset($attachment['path'])) {
                    $fileService->delete($attachment['path']);
                }
            }
        }

        $article->delete();
        return redirect()->route('articles')->with('success', '성공적으로 삭제되었습니다.');
    }

    public function export(Request $request)
    {
        $currentPage = (int) $request->input('page', 1);

        // applyFilters(..., true, ['user'])를 통해 작성자 정보 포함 및 페이지네이션 처리
        $data = Article::applyFilters($request, true, ['user'])->get();

        $headings = ['제목', '작성자', '작성일'];
        $mapping = function ($article) {
            return [
                $article->title,
                $article->user->name ?? '알 수 없음',
                $article->created_at->format('Y-m-d H:i'),
            ];
        };

        return Excel::download(
            new UniversalExport($data, $headings, $mapping),
            '커뮤니티리스트_페이지' . $currentPage . '.xlsx'
        );
    }

    public function pdf(Request $request, $id, \App\Services\PdfService $pdfService)
    {
        $article = Article::findOrFail($id);

        return $pdfService->downloadCustom(
            filename: '게시글',
            view: 'pages.articles.suneditor-pdf',
            data: ['article' => $article]
        );
    }
}
