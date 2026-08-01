from typing import Annotated, Literal

from pydantic import Field, field_validator, model_validator

from app.api.schemas.common import StrictModel


NonEmptyText = Annotated[str, Field(min_length=1)]
CriteriaText = Annotated[str, Field(min_length=1)]


class EvaluationRequest(StrictModel):
    session_id: NonEmptyText
    world_id: NonEmptyText
    level_id: NonEmptyText
    phase_id: NonEmptyText
    grade: int = Field(default=4, ge=1, le=6)
    reading: NonEmptyText
    question: NonEmptyText
    expected_answer: NonEmptyText
    evaluation_criteria: list[CriteriaText] = Field(default_factory=list)
    student_answer: NonEmptyText
    attempt: int = Field(default=1, ge=1)

    @field_validator("evaluation_criteria")
    @classmethod
    def reject_empty_criteria(cls, value: list[str]) -> list[str]:
        return [criterion.strip() for criterion in value]


class ModelEvaluationOutput(StrictModel):
    comprehension_level: Literal["correct", "partial", "incorrect"]
    evidence: NonEmptyText
    feedback: NonEmptyText
    next_question: str | None = None
    show_answer: Literal[False] = False

    @model_validator(mode="after")
    def validate_follow_up(self) -> "ModelEvaluationOutput":
        if self.comprehension_level == "correct" and self.next_question is not None:
            raise ValueError("next_question debe ser null para una respuesta correcta")
        if self.comprehension_level != "correct" and not self.next_question:
            raise ValueError("next_question es obligatorio para respuestas no correctas")
        return self


class Progression(StrictModel):
    phase_completed: bool
    can_advance: bool


class Reward(StrictModel):
    stars_awarded: int = Field(ge=0)
    points_awarded: int = Field(ge=0)


class EvaluationResponse(StrictModel):
    evaluation_id: NonEmptyText
    session_id: NonEmptyText
    world_id: NonEmptyText
    level_id: NonEmptyText
    phase_id: NonEmptyText
    comprehension_level: Literal["correct", "partial", "incorrect"]
    evidence: NonEmptyText
    feedback: NonEmptyText
    next_question: str | None
    show_answer: Literal[False] = False
    progression: Progression
    reward: Reward
    model: NonEmptyText

