import { createBrowserRouter } from "react-router";
import { HomePage } from "../pages/HomePage";
import { NotFoundPage } from "../pages/NotFoundPage";
import { ProblemListPage } from "../pages/ProblemListPage";
import { ProgressPage } from "../pages/ProgressPage";
import { AppLayout } from "./AppLayout";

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
