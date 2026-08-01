from fastapi import APIRouter, Request

from app.api.schemas.evaluation import EvaluationRequest, EvaluationResponse

router = APIRouter(tags=["evaluation"])


@router.post("/evaluate", response_model=EvaluationResponse)
async def evaluate(request: Request, payload: EvaluationRequest) -> EvaluationResponse:
    return await request.app.state.evaluation_service.evaluate(payload)

