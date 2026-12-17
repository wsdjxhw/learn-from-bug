import { javascript } from "@codemirror/lang-javascript";
import { EditorState } from "@codemirror/state";
import { EditorView, lineNumbers } from "@codemirror/view";
import { useEffect, useRef } from "react";

export function CodeEditor() {
  const mount = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (!mount.current) return;

    const editor = new EditorView({
      parent: mount.current,
      extensions: [
        javascript(),
        lineNumbers(),
        EditorState.readOnly.of(true),
        EditorView.editable.of(false),
        EditorView.contentAttributes.of({ "aria-labelledby": "editor-heading" }),
      ],
    });

    return () => editor.destroy();
  }, []);

  return <div className="code-editor" ref={mount} />;
}
