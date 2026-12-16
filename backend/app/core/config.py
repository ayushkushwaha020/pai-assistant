from __future__ import annotations

from functools import lru_cache
from pathlib import Path
from typing import Literal

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


OperatingMode = Literal[
    "NORMAL",
    "LOCAL_PRIVACY",
    "READ_ONLY",
    "CONTROLLED_AUTOMATION",
    "DEVELOPER",
    "MAINTENANCE",
]

PROJECT_ROOT = Path(__file__).resolve().parents[3]


class Settings(BaseSettings):
    """Application settings loaded from environment variables and .env."""

    model_config = SettingsConfigDict(
        env_file=str(PROJECT_ROOT / ".env"),
        env_file_encoding="utf-8",
        extra="ignore",
    )

    app_name: str = Field(default="PAI ASSISTANT", alias="PAI_APP_NAME")
    env: str = Field(default="development", alias="PAI_ENV")
    version: str = "0.1.0-mvp"

    default_organization_id: str = Field(
        default="org-nova-commerce", alias="PAI_ORGANIZATION_ID"
    )
    default_organization_name: str = Field(
        default="Nova Commerce", alias="PAI_ORGANIZATION_NAME"
    )

    backend_host: str = Field(default="127.0.0.1", alias="PAI_BACKEND_HOST")
    backend_port: int = Field(default=8742, alias="PAI_BACKEND_PORT")

    data_dir: Path = Field(
        default=PROJECT_ROOT / "data", alias="PAI_DATA_DIR"
    )
    database_url: str = Field(
        default=f"sqlite:///{(PROJECT_ROOT / 'data' / 'pai_assistant.db').as_posix()}",
        alias="PAI_DATABASE_URL",
    )
    synthetic_data_dir: Path = Field(
        default=PROJECT_ROOT / "synthetic_data", alias="PAI_SYNTHETIC_DATA_DIR"
    )
    allowed_workspace_root: Path = Field(
        default=PROJECT_ROOT / "synthetic_data", alias="PAI_ALLOWED_WORKSPACE_ROOT"
    )
    effectproof_key_dir: Path = Field(
        default=PROJECT_ROOT / "data" / "keys", alias="PAI_EFFECTPROOF_KEY_DIR"
    )

    # Local Intelligence Engine
    local_only_mode: bool = Field(default=True, alias="PAI_LOCAL_ONLY_MODE")
    ollama_base_url: str = Field(
        default="http://127.0.0.1:11434", alias="OLLAMA_BASE_URL"
    )
    ollama_models_dir: Path = Field(
        default=Path("F:/.data/ollama"), alias="OLLAMA_MODELS"
    )
    ollama_no_cloud: bool = Field(default=True, alias="OLLAMA_NO_CLOUD")
    default_model: str = Field(default="qwen2.5:1.5b", alias="PAI_DEFAULT_MODEL")
    embedding_model: str = Field(
        default="nomic-embed-text", alias="PAI_EMBEDDING_MODEL"
    )
    llama_cpp_server_url: str = Field(
        default="http://127.0.0.1:11435", alias="LLAMA_CPP_SERVER_URL"
    )

    # Operating Mode & Sync Gateway
    operating_mode: OperatingMode = Field(
        default="CONTROLLED_AUTOMATION", alias="PAI_OPERATING_MODE"
    )
    sync_gateway_enabled: bool = Field(default=True, alias="PAI_SYNC_GATEWAY_ENABLED")
    sync_token_ttl_seconds: int = Field(default=900, alias="PAI_SYNC_TOKEN_TTL_SECONDS")
    serverpod_url: str = Field(
        default="http://127.0.0.1:8080", alias="PAI_SERVERPOD_URL"
    )
    google_workspace_mode: str = Field(
        default="synthetic", alias="GOOGLE_WORKSPACE_MODE"
    )

    def ensure_directories(self) -> None:
        self.data_dir.mkdir(parents=True, exist_ok=True)
        self.effectproof_key_dir.mkdir(parents=True, exist_ok=True)


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    settings = Settings()
    settings.ensure_directories()
    return settings
