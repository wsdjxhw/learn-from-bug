import { javascript } from "@codemirror/lang-javascript";
import { EditorState } from "@codemirror/state";
import { EditorView, lineNumbers } from "@codemirror/view";
import { useEffect, useRef } from "react";

export function CodeEditor() {
  const mount = useRef<HTMLDivElement>(null);

  // React 提供挂载容器，容器内的编辑器界面由 CodeMirror 管理。
  useEffect(() => {
    if (!mount.current) return;

    const editor = new EditorView({
      parent: mount.current,
      extensions: [
        javascript(),
        lineNumbers(),
        // 骨架阶段保持只读，接入题目初始代码后再开放编辑。
        EditorState.readOnly.of(true),
        EditorView.editable.of(false),
        EditorView.contentAttributes.of({ "aria-labelledby": "editor-heading" }),
      ],
    });

    // 卸载时释放编辑器和监听器，避免开发模式重新挂载时留下旧实例。
    return () => editor.destroy();
  }, []);

  return <div className="code-editor" ref={mount} />;
}
