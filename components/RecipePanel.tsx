"use client";

import { useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { Leaf, Egg, Droplet, UtensilsCrossed, Check } from "lucide-react";
import type { Recipe } from "@/lib/types";

const ICONS = [
  <Leaf className="w-3.5 h-3.5" key="leaf" />,
  <UtensilsCrossed className="w-3.5 h-3.5" key="utensil" />,
  <Egg className="w-3.5 h-3.5" key="egg" />,
  <Droplet className="w-3.5 h-3.5" key="droplet" />,
];

interface RecipePanelProps {
  ingredients: Recipe["ingredients"];
  steps: Recipe["steps"];
}

export default function RecipePanel({ ingredients, steps }: RecipePanelProps) {
  const [completedSteps, setCompletedSteps] = useState<Set<number>>(new Set());
  const [activeStep, setActiveStep] = useState(0);

  const toggleStep = (idx: number) => {
    const next = new Set(completedSteps);
    if (next.has(idx)) {
      next.delete(idx);
    } else {
      next.add(idx);
      const nextActive = steps.findIndex((_, i) => i > idx && !next.has(i));
      if (nextActive !== -1) setActiveStep(nextActive);
    }
    setCompletedSteps(next);
  };

  return (
    <div className="flex-1 lg:w-[60%] space-y-md">
      {/* 준비물 */}
      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ delay: 0.3 }}
        className="bg-surface-container-lowest rounded-xl p-md shadow-sm border border-outline-variant hover:translate-y-[-2px] transition-transform"
      >
        <h3 className="text-headline-md text-on-surface mb-md">준비물</h3>
        <div className="flex flex-wrap gap-sm">
          {ingredients.map((item, i) => (
            <span
              key={item.name}
              className="inline-flex items-center gap-xs px-3 py-1.5 rounded-full bg-secondary-container/30 text-on-secondary-container text-label-sm border border-secondary-container/50"
            >
              {ICONS[i % ICONS.length]} {item.name}
            </span>
          ))}
        </div>
      </motion.div>

      {/* 조리 순서 */}
      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ delay: 0.4 }}
        className="bg-surface-container-lowest rounded-xl p-md shadow-sm border border-outline-variant"
      >
        <div className="flex items-center justify-between mb-md">
          <h3 className="text-headline-md text-on-surface">조리 순서</h3>
          <span className="text-label-sm text-on-surface-variant bg-surface-container-high px-2 py-1 rounded-md">
            {completedSteps.size}/{steps.length} 완료
          </span>
        </div>

        {/* 진행률 바 */}
        <div className="w-full h-1.5 bg-surface-container-high rounded-full mb-md overflow-hidden">
          <motion.div
            className="h-full bg-primary rounded-full"
            initial={{ width: 0 }}
            animate={{ width: steps.length > 0 ? `${(completedSteps.size / steps.length) * 100}%` : "0%" }}
            transition={{ duration: 0.4, ease: "easeOut" }}
          />
        </div>

        {/* 전체 완료 축하 */}
        <AnimatePresence>
          {steps.length > 0 && completedSteps.size === steps.length && (
            <motion.div
              initial={{ opacity: 0, scale: 0.9 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, scale: 0.9 }}
              className="bg-primary-container/30 border border-primary/20 rounded-lg p-3 mb-md text-center"
            >
              <p className="text-label-md text-primary">
                🎉 요리 완성! 이제 맛있게 드세요~
              </p>
            </motion.div>
          )}
        </AnimatePresence>

        <ul className="space-y-sm">
          {steps.map((step, idx) => {
            const isDone = completedSteps.has(idx);
            const isActive = idx === activeStep && !isDone;

            return (
              <motion.li
                key={idx}
                layout
                onClick={() => toggleStep(idx)}
                className={`flex items-start gap-md p-3 rounded-lg cursor-pointer transition-all relative overflow-hidden ${
                  isDone
                    ? "bg-surface-container-low opacity-60"
                    : isActive
                    ? "bg-surface-container shadow-sm border border-outline-variant/30"
                    : "hover:bg-surface-variant"
                }`}
              >
                {/* Active indicator bar */}
                <AnimatePresence>
                  {isActive && (
                    <motion.div
                      layoutId="active-bar"
                      className="absolute left-0 top-0 bottom-0 w-1 bg-primary"
                      initial={{ scaleY: 0 }}
                      animate={{ scaleY: 1 }}
                      exit={{ scaleY: 0 }}
                    />
                  )}
                </AnimatePresence>

                {/* Step Number / Check */}
                <div
                  className={`w-6 h-6 rounded-full border-2 flex items-center justify-center shrink-0 mt-1 transition-colors ${
                    isDone
                      ? "border-primary bg-primary-container text-primary"
                      : isActive
                      ? "border-primary text-primary"
                      : "border-outline text-outline"
                  }`}
                >
                  {isDone ? (
                    <Check className="w-3.5 h-3.5" />
                  ) : (
                    <span className="text-label-sm">{idx + 1}</span>
                  )}
                </div>

                {/* Step Text */}
                <p
                  className={`text-body-md transition-all ${
                    isDone
                      ? "text-on-surface-variant line-through"
                      : "text-on-surface"
                  }`}
                >
                  {step}
                </p>
              </motion.li>
            );
          })}
        </ul>
      </motion.div>
    </div>
  );
}
