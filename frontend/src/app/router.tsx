import { createBrowserRouter } from "react-router";
import { HomePage } from "../pages/HomePage";
import { NotFoundPage } from "../pages/NotFoundPage";
import { ProblemListPage } from "../pages/ProblemListPage";
import { ProgressPage } from "../pages/ProgressPage";
import { AppLayout } from "./AppLayout";

// requiresSession 供后续的会话校验使用。目前可以直接预览这些页面。
export const router = createBrowserRouter([
  {
    Component: AppLayout,
    children: [
      { index: true, Component: HomePage },
      { path: "problems", Component: ProblemListPage },
      {
        path: "problems/:problemId",
        handle: { requiresSession: true },
        HydrateFallback: () => <p role="status">正在加载…</p>,
        // 进入做题页时再加载 CodeMirror，减少首页和题目列表的下载量。
        lazy: async () => {
          const { PracticePage } = await import("../pages/PracticePage");
          return { Component: PracticePage };
        },
      },
      {
        path: "me/progress",
        Component: ProgressPage,
        handle: { requiresSession: true },
      },
      { path: "*", Component: NotFoundPage },
    ],
  },
]);
