import json
import re
from typing import Any
from uuid import uuid4

from app.api.schemas.evaluation import (
    EvaluationRequest,
    EvaluationResponse,
    ModelEvaluationOutput,
    Progression,
    Reward,
)
from app.config import Settings
from app.errors import EdgeError
from app.prompts.evaluation_prompt import build_evaluation_prompt, evaluation_output_schema


class EvaluationService:
    _FOLLOW_UP_QUESTION = "¿Qué detalle de la lectura te ayuda a responder la pregunta?"

    def __init__(self, ollama_client, settings: Settings) -> None:
        self.ollama_client = ollama_client
        self.settings = settings

    async def evaluate(self, request: EvaluationRequest) -> EvaluationResponse:
        prompt = build_evaluation_prompt(
            reading=request.reading,
            question=request.question,
            expected_answer=request.expected_answer,
            evaluation_criteria=request.evaluation_criteria,
            student_answer=request.student_answer,
        )
        raw_content = await self.ollama_client.generate_evaluation(
            prompt,
            evaluation_output_schema(),
        )
        model_output = self._parse_model_output(raw_content)
        is_correct = model_output.comprehension_level == "correct"

        return EvaluationResponse(
            evaluation_id=f"evaluation-{uuid4()}",
            session_id=request.session_id,
            world_id=request.world_id,
            level_id=request.level_id,
            phase_id=request.phase_id,
            comprehension_level=model_output.comprehension_level,
            evidence=model_output.evidence,
            feedback=model_output.feedback,
            next_question=model_output.next_question,
            show_answer=False,
            progression=Progression(
                phase_completed=is_correct,
                can_advance=is_correct,
            ),
            reward=Reward(
                stars_awarded=1 if is_correct else 0,
                points_awarded=10 if is_correct else 0,
            ),
            model=self.settings.ollama_model,
        )

    @staticmethod
    def _parse_model_output(raw_content: str) -> ModelEvaluationOutput:
        cleaned = EvaluationService._clean_model_output(raw_content)
        try:
            payload = json.loads(cleaned)
        except json.JSONDecodeError as exc:
            raise EdgeError(
                code="MODEL_INVALID_RESPONSE",
                message="Gemma devolvió JSON inválido.",
                status_code=502,
                retryable=False,
            ) from exc

        try:
            payload = EvaluationService._normalize_ollama_output(payload)
            return ModelEvaluationOutput.model_validate(payload)
        except ValueError as exc:
            raise EdgeError(
                code="MODEL_INVALID_RESPONSE",
                message="Gemma devolvió una evaluación incompatible con el contrato.",
                status_code=502,
                retryable=False,
            ) from exc

    @classmethod
    def _normalize_ollama_output(cls, payload: Any) -> dict[str, Any]:
        """Normalize known Gemma output variants before strict validation.

        Some local Gemma/Ollama builds return a valid JSON object using the
        older ``score``/``justification`` shape even when a JSON Schema is
        supplied. The public API remains strict: this adapter only accepts
        that known shape and emits the exact YachAI model contract.
        """

        if not isinstance(payload, dict):
            raise ValueError("La salida del modelo debe ser un objeto JSON")

        # A response that already uses the YachAI field names is validated
        # strictly by Pydantic, including rejection of additional fields.
        if "comprehension_level" not in payload and "score" in payload:
            level = cls._legacy_level(payload.get("score"))
            feedback = payload.get("feedback")
            if level is None or not isinstance(feedback, str) or not feedback.strip():
                raise ValueError("La variante score del modelo no es compatible")

            # The legacy model may include analysis or the expected answer in
            # its feedback. Use safe, short API copy for non-correct answers
            # so the edge never leaks the answer while asking for another try.
            return {
                "comprehension_level": level,
                "evidence": cls._legacy_evidence(level),
                "feedback": cls._legacy_feedback(level),
                "next_question": (
                    None if level == "correct" else cls._FOLLOW_UP_QUESTION
                ),
                "show_answer": False,
            }

        # Gemma can follow the public field names but still omit the required
        # guidance for a non-correct answer. Fill only that deterministic
        # server-owned field; Pydantic continues to reject other contract
        # violations and additional fields.
        level = payload.get("comprehension_level")
        next_question = payload.get("next_question")
        if level in {"partial", "incorrect"} and not (
            isinstance(next_question, str) and next_question.strip()
        ):
            normalized = dict(payload)
            normalized["next_question"] = cls._FOLLOW_UP_QUESTION
            return normalized
        return payload

    @staticmethod
    def _legacy_level(value: Any) -> str | None:
        if not isinstance(value, str):
            return None
        normalized = re.sub(r"[^\w\s]", "", value.strip().lower())
        normalized = " ".join(normalized.split())
        return {
            "correct": "correct",
            "correcto": "correct",
            "correcta": "correct",
            "complete": "correct",
            "completo": "correct",
            "completa": "correct",
            "partial": "partial",
            "parcial": "partial",
            "incomplete": "partial",
            "incompleto": "partial",
            "incompleta": "partial",
            "partially correct": "partial",
            "parcialmente correcto": "partial",
            "parcialmente correcta": "partial",
            "incorrect": "incorrect",
            "incorrecto": "incorrect",
            "incorrecta": "incorrect",
            "wrong": "incorrect",
        }.get(normalized)

    @staticmethod
    def _legacy_evidence(level: str) -> str:
        return {
            "correct": "La respuesta está respaldada por la información relevante de la lectura.",
            "partial": "La respuesta incluye una idea relacionada, pero le falta un detalle de la lectura.",
            "incorrect": "La respuesta no está respaldada completamente por la información de la lectura.",
        }[level]

    @staticmethod
    def _legacy_feedback(level: str) -> str:
        return {
            "correct": "¡Muy bien! Tu respuesta coincide con la lectura.",
            "partial": "Vas por buen camino. Revisa la lectura para encontrar el detalle que falta.",
            "incorrect": "Revisa la lectura y vuelve a intentarlo con información que aparezca allí.",
        }[level]

    @staticmethod
    def _clean_model_output(raw_content: str) -> str:
        content = raw_content.strip()
        content = re.sub(
            r"<\|channel\|>thought.*?(?=<\|channel\|>final|$)",
            "",
            content,
            flags=re.DOTALL,
        )
        content = content.replace("<|channel|>final", "").strip()
        if content.startswith("```") and content.endswith("```"):
            content = re.sub(r"^```(?:json)?\s*", "", content)
            content = re.sub(r"\s*```$", "", content)
        return content.strip()
