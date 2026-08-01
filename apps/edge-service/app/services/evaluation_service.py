import json
import re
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
            return ModelEvaluationOutput.model_validate(payload)
        except ValueError as exc:
            raise EdgeError(
                code="MODEL_INVALID_RESPONSE",
                message="Gemma devolvió una evaluación incompatible con el contrato.",
                status_code=502,
                retryable=False,
            ) from exc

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

