@props(['id', 'name' => '', 'value' => '', 'height' => '200px', 'placeholder' => ''])

<div class="w-full text-gray-800"
    x-data="{ 
         content: '',
         init() {
             this.$nextTick(() => {
                 const editor = SUNEDITOR.create(this.$refs.editorElement, {
                     width: '100%',
                     height: '{{ $height }}',
                     placeholder: '{{ $placeholder }}',
                     // 추가한 폰트 리스트 적용
                     font: [
                         'Pretendard',
                         'Noto Sans KR',
                         'NanumGothic',
                         'Arial',
                         'tahoma',
                         'Verdana'
                     ],
                     defaultFont: 'Pretendard', // 기본 폰트 설정
                     // 1. 주요 추가 기능 옵션
                     lang: (typeof SUNEDITOR_LANG !== 'undefined') ? SUNEDITOR_LANG['ko'] : null,
                     stickyToolbar: 0,        // 툴바 상단 고정
                     charCounter: true,       // 글자 수 표시
                     resizingBar: true,       // 하단 리사이징 바 활성화
                     display: 'block',
                     
                     // 2. 툴바 버튼 그룹화
                     buttonList: [
                         ['undo', 'redo'],
                         ['font', 'fontSize', 'formatBlock'],
                         ['paragraphStyle', 'blockquote'],
                         ['bold', 'underline', 'italic', 'strike', 'subscript', 'superscript'],
                         ['fontColor', 'hiliteColor', 'textStyle'],
                         ['removeFormat'],
                         ['outdent', 'indent'],
                         ['align', 'horizontalRule', 'list', 'lineHeight'],
                         ['table', 'link', 'image', 'video'],
                         ['fullScreen', 'showBlocks', 'codeView'],
                         ['preview', 'print']
                     ]
                 });
                 
                 // 데이터 동기화
                 editor.onChange = (content) => { 
                     this.content = content;
                     // 💡 중요: 실제 textarea 요소의 value 값을 에디터 내용으로 동기화합니다.
                     this.$refs.editorElement.value = content; 
                     this.$dispatch('input', content); 
                 };
             });
         }
     }">

    <!-- 실제 데이터가 담길 textarea (x-ref 사용) -->
    <textarea
        x-ref="editorElement"
        id="{{ $id }}"
        name="{{ $name }}"
        style="display:none;">{!! $value !!}</textarea>
</div>